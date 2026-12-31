#!/usr/bin/env python3
"""本机离线语音转写服务（OpenAI 兼容 /v1/audio/transcriptions）。

给 App 的「两段式：ASR + LLM」通道提供第一段语音转写，模型为
VoxNexus-ASR-zh-28M-v1（端侧 28M 中文 Zipformer2 转写模型，用 sherpa-onnx 运行）。
音频只在本机处理，不上传云端。

用法：
    pip install sherpa-onnx numpy
    python tool/asr_server.py                       # 默认 127.0.0.1:8765
    python tool/asr_server.py --port 8765 --threads 4
    python tool/asr_server.py --host 0.0.0.0        # 允许同一 Wi-Fi 下的手机访问

模型目录（--model-dir，默认 tool/asr_models/voxnexus-asr-zh-28m）需包含：
- offline/encoder.onnx、decoder.onnx、joiner.onnx、tokens.txt：整段离线导出，精度最好（推荐）
- 或 int8/ 下同名的流式导出：体积更小，精度略低，整段转写会按流式上下文截断

App 设置页（通道选「两段式」）：
- ASR 模型名称：VoxNexus-ASR-zh-28M-v1
- ASR Base URL：http://127.0.0.1:8765/v1
- ASR API Key：任意非空字符串（如 local）

模型权重不随仓库分发：需要先在 Hugging Face 模型页同意 VoxNexus ASR Community License 1.0
后下载；商用前需完成免费注册，并在产品中标注 “Powered by VoxNexus”。
"""
from __future__ import annotations

import argparse
import email.parser
import email.policy
import inspect
import json
import os
import shutil
import subprocess
import sys
import tempfile
import threading
import time
import uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit

MODEL_NAME = "VoxNexus-ASR-zh-28M-v1"
SAMPLE_RATE = 16000
MODEL_FILES = ("encoder.onnx", "decoder.onnx", "joiner.onnx", "tokens.txt")
SERVER_DIR = os.path.dirname(os.path.abspath(__file__))
DEFAULT_MODEL_DIR = os.path.join(SERVER_DIR, "asr_models", "voxnexus-asr-zh-28m")


def _print(msg: str) -> None:
    print(msg, flush=True)


def _supported_kwargs(fn, kwargs: dict) -> tuple[dict, list[str]]:
    """只传当前 sherpa-onnx 版本认识的参数，避免不同版本签名差异导致启动失败。"""
    accepted = set(inspect.signature(fn).parameters)
    kept = {k: v for k, v in kwargs.items() if k in accepted}
    dropped = sorted(set(kwargs) - set(kept))
    return kept, dropped


class ModelNotFound(RuntimeError):
    pass


def resolve_model_files(model_dir: str) -> tuple[str, str]:
    """返回 (运行模式, 模型目录)：offline = 整段离线导出，streaming = 流式导出。"""
    candidates = [
        ("offline", os.path.join(model_dir, "offline")),
        ("streaming", os.path.join(model_dir, "int8")),
        ("offline", model_dir),
    ]
    for mode, folder in candidates:
        if all(os.path.isfile(os.path.join(folder, name)) for name in MODEL_FILES):
            return mode, folder
    raise ModelNotFound(model_dir)


def load_model_missing_help(model_dir: str) -> str:
    return (
        f"未找到模型文件：{model_dir}\n"
        "请先在 Hugging Face 模型页申请并下载 VoxNexus-ASR-zh-28M-v1 的 offline/ 目录：\n"
        "  pip install -U huggingface_hub\n"
        "  hf download voxnexusai/VoxNexus-ASR-zh-28M-v1 config.json "
        "offline/encoder.onnx offline/decoder.onnx offline/joiner.onnx offline/tokens.txt "
        f'offline/SHA256SUMS offline/export_info.json --local-dir "{model_dir}"\n'
        "也可以把命令里的 offline/ 换成 int8/（流式导出，体积更小、精度略低）。"
    )


class Transcriber:
    """加载 sherpa-onnx 识别器并串行执行转写（识别器实例不保证并发安全）。"""

    def __init__(
        self,
        model_dir: str,
        threads: int,
        decoding_method: str,
        max_active_paths: int,
        blank_penalty: float,
    ) -> None:
        import sherpa_onnx

        self.mode, folder = resolve_model_files(model_dir)
        self.folder = folder
        files = {name: os.path.join(folder, name) for name in MODEL_FILES}
        self._lock = threading.Lock()
        self._decode_stream = None

        if self.mode == "offline":
            fn = sherpa_onnx.OfflineRecognizer.from_transducer
            kwargs = dict(
                tokens=files["tokens.txt"],
                encoder=files["encoder.onnx"],
                decoder=files["decoder.onnx"],
                joiner=files["joiner.onnx"],
                num_threads=threads,
                sample_rate=SAMPLE_RATE,
                feature_dim=80,
                decoding_method=decoding_method,
                max_active_paths=max_active_paths,
                blank_penalty=blank_penalty,
                provider="cpu",
            )
            kept, dropped = _supported_kwargs(fn, kwargs)
            if dropped:
                _print(f"[asr] 当前 sherpa-onnx 不支持这些参数，已忽略：{', '.join(dropped)}")
            self._rec = fn(**kept)
            self._decode_stream = lambda rec, samples: self._decode_offline(rec, samples)
        else:
            fn = sherpa_onnx.OnlineRecognizer.from_transducer
            kwargs = dict(
                tokens=files["tokens.txt"],
                encoder=files["encoder.onnx"],
                decoder=files["decoder.onnx"],
                joiner=files["joiner.onnx"],
                num_threads=threads,
                sample_rate=SAMPLE_RATE,
                feature_dim=80,
                decoding_method="greedy_search",
                enable_endpoint_detection=False,
                provider="cpu",
            )
            kept, dropped = _supported_kwargs(fn, kwargs)
            if dropped:
                _print(f"[asr] 当前 sherpa-onnx 不支持这些参数，已忽略：{', '.join(dropped)}")
            self._rec = fn(**kept)
            self._decode_stream = lambda rec, samples: self._decode_streaming(rec, samples)

    @staticmethod
    def _decode_offline(rec, samples) -> str:
        stream = rec.create_stream()
        stream.accept_waveform(SAMPLE_RATE, samples)
        rec.decode_stream(stream)
        return stream.result.text.strip()

    @staticmethod
    def _decode_streaming(rec, samples) -> str:
        import numpy as np

        stream = rec.create_stream()
        stream.accept_waveform(SAMPLE_RATE, samples)
        # 流式模型需要一点尾部静音把最后一个字“推”出来。
        stream.accept_waveform(SAMPLE_RATE, np.zeros(int(SAMPLE_RATE * 0.66), dtype=np.float32))
        stream.input_finished()
        while rec.is_ready(stream):
            rec.decode_stream(stream)
        return rec.get_result(stream).strip()

    def describe(self) -> str:
        kind = "整段离线（offline）" if self.mode == "offline" else "流式导出（int8）"
        return f"{MODEL_NAME} · {kind} · {self.folder}"

    def transcribe(self, samples) -> str:
        with self._lock:
            return self._decode_stream(self._rec, samples)


def decode_audio(ffmpeg: str, body: bytes, suffix: str) -> "object":
    """把任意常见格式（wav / mp3 / m4a / aac / ogg / webm）解码为 16 kHz 单声道 float32。"""
    import numpy as np

    fd, path = tempfile.mkstemp(prefix="asr_", suffix=suffix)
    try:
        with os.fdopen(fd, "wb") as f:
            f.write(body)
        cmd = [
            ffmpeg, "-hide_banner", "-loglevel", "error", "-nostdin", "-i", path,
            "-vn", "-f", "f32le", "-acodec", "pcm_f32le", "-ac", "1", "-ar", str(SAMPLE_RATE), "-",
        ]
        try:
            proc = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=180)
        except subprocess.TimeoutExpired as e:
            raise ValueError("音频解码超时（超过 180 秒）") from e
        if proc.returncode != 0:
            detail = proc.stderr.decode("utf-8", "replace").strip().splitlines()
            hint = detail[-1] if detail else f"ffmpeg 退出码 {proc.returncode}"
            raise ValueError(f"音频解码失败：{hint[:300]}")
        samples = np.frombuffer(proc.stdout, dtype=np.float32)
        if samples.size == 0:
            raise ValueError("音频为空或无法解码")
        return samples.astype(np.float32, copy=True)
    finally:
        try:
            os.remove(path)
        except OSError:
            pass


def parse_multipart(content_type: str, body: bytes):
    """解析 multipart/form-data，返回 (普通字段, 文件字节, 文件名)。只认第一个名为 file 的文件。"""
    raw = (
        b"Content-Type: " + content_type.encode("latin-1", "replace") + b"\r\n"
        b"MIME-Version: 1.0\r\n\r\n" + body
    )
    msg = email.parser.BytesParser(policy=email.policy.default).parsebytes(raw)
    if not msg.is_multipart():
        raise ValueError("请求不是 multipart/form-data")
    fields: dict[str, str] = {}
    file_bytes = None
    file_name = "audio.bin"
    for part in msg.iter_parts():
        name = part.get_param("name", header="content-disposition")
        payload = part.get_payload(decode=True) or b""
        if name == "file" and file_bytes is None:
            file_bytes = payload
            file_name = part.get_filename() or file_name
        elif name:
            fields[name] = payload.decode("utf-8", "replace")
    return fields, file_bytes, file_name


def safe_suffix(file_name: str) -> str:
    ext = os.path.splitext(file_name)[1].lower().lstrip(".")
    if ext and ext.isalnum() and len(ext) <= 5:
        return "." + ext
    return ".bin"


def make_handler(transcriber: Transcriber, ffmpeg: str, max_body: int):
    import numpy as np

    class Handler(BaseHTTPRequestHandler):
        server_version = "VoxNexusLocalASR/1.0"
        protocol_version = "HTTP/1.1"

        def log_message(self, fmt, *args):  # 关闭默认逐请求 stderr 日志，改用下面的 _log
            pass

        def _log(self, msg: str) -> None:
            _print(f"[asr] {time.strftime('%H:%M:%S')} {msg}")

        def _cors(self) -> None:
            self.send_header("Access-Control-Allow-Origin", "*")
            self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
            self.send_header("Access-Control-Allow-Headers", "Authorization, Content-Type, Accept")
            self.send_header("Access-Control-Max-Age", "600")
            self.send_header("Cross-Origin-Resource-Policy", "cross-origin")
            if self.headers.get("Access-Control-Request-Private-Network") == "true":
                self.send_header("Access-Control-Allow-Private-Network", "true")

        def _json(self, status: int, payload: dict) -> None:
            data = json.dumps(payload, ensure_ascii=False).encode("utf-8")
            self.send_response(status)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(data)))
            self._cors()
            self.end_headers()
            self.wfile.write(data)

        def _error(self, status: int, message: str) -> None:
            self._json(status, {"error": {"message": message, "type": "invalid_request_error"}})

        def do_OPTIONS(self):  # noqa: N802
            self.send_response(204)
            self._cors()
            self.send_header("Content-Length", "0")
            self.end_headers()

        def do_GET(self):  # noqa: N802
            if urlsplit(self.path).path.rstrip("/") == "/health":
                self._json(200, {"status": "ok", "model": MODEL_NAME, "runtime": transcriber.describe()})
            else:
                self._error(404, "只提供 GET /health 与 POST /v1/audio/transcriptions")

        def do_POST(self):  # noqa: N802
            path = urlsplit(self.path).path.rstrip("/")
            if not path.endswith("/audio/transcriptions"):
                self._error(404, "未知路径，请使用 POST /v1/audio/transcriptions")
                return
            try:
                length = int(self.headers.get("Content-Length", ""))
            except ValueError:
                self._error(411, "缺少 Content-Length")
                return
            if length <= 0:
                self._error(400, "请求体为空")
                return
            if length > max_body:
                self._error(413, f"音频过大（上限 {max_body // (1024 * 1024)} MB）")
                return
            body = self._read_body(length)
            if body is None:
                return
            try:
                content_type = self.headers.get("Content-Type", "")
                if content_type.lower().startswith("multipart/form-data"):
                    fields, file_bytes, file_name = parse_multipart(content_type, body)
                    model = fields.get("model", "")
                    suffix = safe_suffix(file_name)
                else:
                    # 兼容直接 POST 原始音频字节（Content-Type: audio/* 或 application/octet-stream）。
                    model = ""
                    file_bytes = body
                    suffix = ".bin"
                if not file_bytes:
                    raise ValueError("请求里没有找到 file 字段的音频")
                started = time.time()
                self._log(f"收到 {file_name if content_type.lower().startswith('multipart') else 'raw'} "
                          f"{len(file_bytes) / 1024:.0f} KB · model={model or '(未指定)'}")
                samples = decode_audio(ffmpeg, file_bytes, suffix)
                text = transcriber.transcribe(samples)
                self._log(f"完成：音频 {samples.size / SAMPLE_RATE:.1f}s → {len(text)} 字，"
                          f"用时 {time.time() - started:.2f}s")
                self._json(200, {"text": text})
            except ValueError as e:
                self._log(f"请求无效：{e}")
                self._error(400, str(e))
            except Exception as e:  # noqa: BLE001 - 单次推理失败不应让服务退出
                self._log(f"内部错误：{type(e).__name__}: {e}")
                self._error(500, f"转写失败：{type(e).__name__}: {e}")

        def _read_body(self, length: int):
            chunks = []
            remaining = length
            while remaining > 0:
                chunk = self.rfile.read(min(remaining, 1024 * 1024))
                if not chunk:
                    break
                chunks.append(chunk)
                remaining -= len(chunk)
            data = b"".join(chunks)
            if len(data) != length:
                self._error(400, "请求体读取不完整")
                return None
            return data

    return Handler


class AsrServer(ThreadingHTTPServer):
    daemon_threads = True
    allow_reuse_address = True


def main() -> int:
    parser = argparse.ArgumentParser(description="本机离线语音转写服务（OpenAI 兼容 /v1/audio/transcriptions）")
    parser.add_argument("--model-dir", default=DEFAULT_MODEL_DIR, help="模型目录（含 offline/ 或 int8/）")
    parser.add_argument("--host", default="127.0.0.1", help="监听地址；手机要访问时用 0.0.0.0")
    parser.add_argument("--port", type=int, default=8765)
    parser.add_argument("--threads", type=int, default=2, help="sherpa-onnx 推理线程数")
    parser.add_argument("--decoding-method", default="modified_beam_search",
                        help="offline 导出的解码方式：modified_beam_search（模型卡推荐）或 greedy_search")
    parser.add_argument("--max-active-paths", type=int, default=4)
    parser.add_argument("--blank-penalty", type=float, default=0.6)
    parser.add_argument("--max-mb", type=int, default=60, help="单次上传大小上限（MB）")
    parser.add_argument("--ffmpeg", default=None, help="ffmpeg 可执行文件路径（默认从 PATH 查找）")
    args = parser.parse_args()
    # Windows 控制台 / 重定向到文件时默认用本地代码页（GBK），统一成 UTF-8 避免中文日志乱码。
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")
        except (AttributeError, ValueError):
            pass

    try:
        import numpy  # noqa: F401
        import sherpa_onnx  # noqa: F401
    except ImportError as e:
        _print(f"缺少依赖：{e}\n请先执行：pip install sherpa-onnx numpy")
        return 2

    ffmpeg = args.ffmpeg or shutil.which("ffmpeg")
    if not ffmpeg:
        _print("没有找到 ffmpeg。本服务用它把 mp3 / m4a / webm 等格式解码为 16 kHz 单声道，\n"
               "请安装 ffmpeg 并加入 PATH，或用 --ffmpeg 指定可执行文件路径。")
        return 2

    try:
        transcriber = Transcriber(
            model_dir=os.path.abspath(args.model_dir),
            threads=args.threads,
            decoding_method=args.decoding_method,
            max_active_paths=args.max_active_paths,
            blank_penalty=args.blank_penalty,
        )
    except ModelNotFound as e:
        _print(load_model_missing_help(str(e)))
        return 2
    except Exception as e:  # noqa: BLE001
        _print(f"模型加载失败：{type(e).__name__}: {e}")
        return 2

    handler = make_handler(transcriber, ffmpeg, args.max_mb * 1024 * 1024)
    try:
        server = AsrServer((args.host, args.port), handler)
    except OSError as e:
        _print(f"无法监听 {args.host}:{args.port}：{e}")
        return 2

    _print(f"本机离线语音转写服务已启动：{transcriber.describe()}")
    _print(f"  转写接口：POST http://{args.host}:{args.port}/v1/audio/transcriptions")
    _print(f"  健康检查：GET  http://{args.host}:{args.port}/health")
    _print("  App 设置页（两段式）：ASR 模型名称填 VoxNexus-ASR-zh-28M-v1；"
           f"ASR Base URL 填 http://127.0.0.1:{args.port}/v1；ASR API Key 任意非空。")
    if args.host == "0.0.0.0":
        _print("  已监听所有网卡：同一 Wi-Fi 下的手机请把 127.0.0.1 换成这台电脑的局域网 IP。")
    _print("按 Ctrl+C 停止。")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        _print("\n已停止。")
    finally:
        server.server_close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
