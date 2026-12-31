本目录用于 VoxNexus-ASR-zh-28M-v1 的 int8/（流式）导出，文件为 encoder.onnx、decoder.onnx、joiner.onnx、tokens.txt。
App 只在 offline/ 与 offline-int8/ 都不完整时才回落到本目录；当前未放入 int8/ 权重（已放入 ../offline-int8/）；本目录的 *.onnx 与 tokens.txt 被 .gitignore 忽略，不入版本库。
