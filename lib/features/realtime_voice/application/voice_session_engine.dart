import 'dart:async';

import '../../scenarios/domain/scenario_models.dart';
import '../../settings/domain/ai_config.dart';
import '../domain/voice_session_models.dart';

/// 实时语音对练引擎抽象：后续可接入 WebRTC / LiveKit / 实时多模态 API。
abstract class VoiceSessionEngine {
  VoiceSessionSnapshot get snapshot;

  Stream<VoiceSessionSnapshot> get snapshots;

  /// 使用场景的 realtimeSystemPrompt 与当前 AI 配置建立会话。
  Future<void> connect({required ScenarioDraft scenario, required AiConfig config});

  Future<void> setPaused(bool paused);

  /// 结束当前用户发言轮次并提交给模型。
  Future<void> commitUserTurn();

  /// 打断模型当前发言。
  Future<void> interrupt();

  Future<void> end();

  Future<void> dispose();
}

/// 预留占位实现：任何连接尝试都会以明确的未实现错误反馈，而不是静默失败。
class ReservedVoiceSessionEngine implements VoiceSessionEngine {
  ReservedVoiceSessionEngine() : _snapshot = const VoiceSessionSnapshot();

  static const String unavailableMessage = '实时语音预训练是预留能力：界面与接口骨架已就绪，当前版本尚未接入实时语音引擎。请先使用“录音复盘 / 预训练”完成分析。';

  final StreamController<VoiceSessionSnapshot> _controller =
      StreamController<VoiceSessionSnapshot>.broadcast();
  VoiceSessionSnapshot _snapshot;

  @override
  VoiceSessionSnapshot get snapshot => _snapshot;

  @override
  Stream<VoiceSessionSnapshot> get snapshots => _controller.stream;

  void _emit(VoiceSessionSnapshot next) {
    _snapshot = next;
    if (!_controller.isClosed) _controller.add(next);
  }

  @override
  Future<void> connect({required ScenarioDraft scenario, required AiConfig config}) async {
    _emit(_snapshot.copyWith(status: VoiceSessionStatus.error, errorMessage: unavailableMessage));
    throw UnsupportedError(unavailableMessage);
  }

  @override
  Future<void> setPaused(bool paused) async {}

  @override
  Future<void> commitUserTurn() async {}

  @override
  Future<void> interrupt() async {}

  @override
  Future<void> end() async {
    _emit(_snapshot.copyWith(status: VoiceSessionStatus.ended));
  }

  @override
  Future<void> dispose() async {
    await _controller.close();
  }
}
