/// 实时语音对练（预留能力）的领域模型。
///
/// 阶段 1–3 只落地接口与数据表（conversation_turns），不接入真实 WebRTC / LiveKit。
enum VoiceSessionStatus {
  idle,
  connecting,
  active,
  paused,
  ended,
  error;

  String get label => switch (this) {
        VoiceSessionStatus.idle => '未开始',
        VoiceSessionStatus.connecting => '连接中',
        VoiceSessionStatus.active => '预训练中',
        VoiceSessionStatus.paused => '已暂停',
        VoiceSessionStatus.ended => '已结束',
        VoiceSessionStatus.error => '连接异常',
      };
}

/// 单个对话轮次（写入 conversation_turns 表）。
class VoiceTurnDraft {
  const VoiceTurnDraft({
    required this.turnIndex,
    required this.role,
    this.transcript = '',
    this.audioRef = '',
    this.startMs = 0,
    this.endMs = 0,
    this.feedbackJson = '',
  });

  final int turnIndex;

  /// user / assistant / system
  final String role;
  final String transcript;
  final String audioRef;
  final int startMs;
  final int endMs;
  final String feedbackJson;
}

/// 引擎状态快照。
class VoiceSessionSnapshot {
  const VoiceSessionSnapshot({
    this.status = VoiceSessionStatus.idle,
    this.turns = const [],
    this.errorMessage = '',
  });

  final VoiceSessionStatus status;
  final List<VoiceTurnDraft> turns;
  final String errorMessage;

  VoiceSessionSnapshot copyWith({
    VoiceSessionStatus? status,
    List<VoiceTurnDraft>? turns,
    String? errorMessage,
  }) {
    return VoiceSessionSnapshot(
      status: status ?? this.status,
      turns: turns ?? this.turns,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
