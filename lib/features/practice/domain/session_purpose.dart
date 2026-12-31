/// 一次记录的用途：复盘已发生的沟通，或为即将到来的沟通做预训练。
enum SessionPurpose {
  review,
  pretrain;

  String get wire => name;

  /// 短标签（用于胶囊、分段控件）。
  String get label => switch (this) {
    SessionPurpose.review => '复盘',
    SessionPurpose.pretrain => '预训练',
  };

  /// 报告页标题。
  String get reportTitle => switch (this) {
    SessionPurpose.review => '复盘报告',
    SessionPurpose.pretrain => '预训练反馈',
  };

  /// 动作文案（按钮 / 过程提示）。
  String get actionLabel => switch (this) {
    SessionPurpose.review => '开始复盘',
    SessionPurpose.pretrain => '开始预训练',
  };

  String get analyzingLabel => switch (this) {
    SessionPurpose.review => 'AI 正在复盘…',
    SessionPurpose.pretrain => 'AI 正在生成预训练反馈…',
  };

  /// 失败重试按钮文案。
  String get retryLabel => switch (this) {
    SessionPurpose.review => '重试复盘',
    SessionPurpose.pretrain => '重试预训练',
  };

  /// 录音区标题。
  String get recordTitle => switch (this) {
    SessionPurpose.review => '回放当时说了什么',
    SessionPurpose.pretrain => '预演一遍即将说的话',
  };

  /// 上传区标题。
  String get uploadTitle => switch (this) {
    SessionPurpose.review => '上传一段当时的沟通音频',
    SessionPurpose.pretrain => '上传一段预演音频',
  };

  /// 录音前的小提示。
  String get recordHint => switch (this) {
    SessionPurpose.review =>
      '支持暂停 / 继续 · 单次最长 15 分钟\n回放当时的录音，或在安静环境中口述一遍；首次使用需要授权麦克风',
    SessionPurpose.pretrain =>
      '支持暂停 / 继续 · 单次最长 15 分钟\n在安静环境中预演一次，像真的上场一样开口；首次使用需要授权麦克风',
  };

  /// 分析中提示。
  String get analyzingHint => switch (this) {
    SessionPurpose.review => '正在转写并复盘，通常需要 10–40 秒，请保持页面打开…',
    SessionPurpose.pretrain => '正在转写并生成预训练反馈，通常需要 10–40 秒，请保持页面打开…',
  };

  /// 结果保存提示。
  String get savedHint => switch (this) {
    SessionPurpose.review => '复盘报告会保存到“记录”，可随时回看、对比版本或调整 Prompt 重新复盘。',
    SessionPurpose.pretrain => '预训练反馈会保存到“记录”，上场前可随时回看、对比版本或调整 Prompt 重新生成。',
  };

  /// 页面上的一句话说明。
  String get guidance => switch (this) {
    SessionPurpose.review =>
      '回放一段真实发生过的沟通（会议发言、汇报、面试、客户通话…），让 AI 按考核维度帮你拆解得失、提炼下次可以复用的说法。',
    SessionPurpose.pretrain => '重要沟通开始前，先在这个场景里预演一遍，带着结构化的反馈与改写示范上场。',
  };

  /// 题目区副标题。
  String get questionHint => switch (this) {
    SessionPurpose.review => '选一个最接近当时情境的题目，或直接自由表达',
    SessionPurpose.pretrain => '选一个引导题目，或直接自由表达你想预演的内容',
  };

  /// 录音 / 上传区的说明。
  String get captureHint => switch (this) {
    SessionPurpose.review => '回放当时的录音或上传已有音频；如果没来得及录，也可以现在口述一遍当时说了什么',
    SessionPurpose.pretrain => '录下你的预演或上传已有音频，AI 会按考核维度给出反馈',
  };

  /// 补充备注的占位提示。
  String get noteHint => switch (this) {
    SessionPurpose.review => '例如：这是周三项目周会上的发言，听众是部门负责人，我当时想争取项目立项',
    SessionPurpose.pretrain => '例如：下周要向部门负责人汇报，想争取项目立项，我最担心讲不清价值',
  };

  String get noteTitle => switch (this) {
    SessionPurpose.review => '情境备注',
    SessionPurpose.pretrain => '背景备注',
  };

  String get emptyGuide => switch (this) {
    SessionPurpose.review => '先录下或上传一段真实沟通，AI 会按维度拆解得失并给出改写示范。',
    SessionPurpose.pretrain => '先录下或上传一段预演，AI 会给出维度评分与上场前的行动清单。',
  };

  static SessionPurpose parse(String? value) {
    return SessionPurpose.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SessionPurpose.review,
    );
  }
}
