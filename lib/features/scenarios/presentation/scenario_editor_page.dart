import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/prompt/prompt_composer.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/app_back_button.dart';
import '../../../core/ui/app_background.dart';
import '../../../core/ui/buttons.dart';
import '../../../core/ui/feedback.dart';
import '../../../core/ui/inputs.dart';
import '../../../core/ui/page.dart';
import '../../../core/ui/pills.dart';
import '../../../core/ui/scenario_visuals.dart';
import '../../../core/ui/section_card.dart';
import '../../../core/ui/state_views.dart';
import '../application/scenario_providers.dart';
import '../domain/scenario_models.dart';

part 'scenario_editor_page_parts/logic.dart';
part 'scenario_editor_page_parts/left_column.dart';
part 'scenario_editor_page_parts/right_column.dart';
part 'scenario_editor_page_parts/rubric_widgets.dart';

const String _kNewScenarioTemplate =
    '''你是一位资深的沟通教练。请针对「{{scenario_name}}」场景下的这段表达进行专业评估。

【考核维度】
{{rubric_list}}

【本次题目】{{question_text}}
【音频时长】{{duration_sec}} 秒
【表达者的补充说明】{{custom_note}}

请先忠实转写音频内容，再严格按考核维度逐项评分，指出最值得改进的问题，并给出可直接照做的改写示范。''';

/// 场景新建 / 编辑页：基本信息、考核维度、示例题目、Prompt 编辑与预览、修订历史。
class ScenarioEditorPage extends ConsumerStatefulWidget {
  const ScenarioEditorPage({super.key, this.scenarioId});

  final String? scenarioId;

  @override
  ConsumerState<ScenarioEditorPage> createState() => _ScenarioEditorPageState();
}

class _ScenarioEditorPageState extends ConsumerState<ScenarioEditorPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _desc = TextEditingController();
  final TextEditingController _prompt = TextEditingController();
  final TextEditingController _realtime = TextEditingController();
  final List<_RubricDraft> _rubric = [];
  final List<TextEditingController> _samples = [];

  String _iconKey = 'message-circle';
  String _accentColor = '#4F6BFF';

  ScenarioRow? _original;
  bool _loading = true;
  bool _loadFailed = false;
  bool _saving = false;
  bool _showPreview = false;

  bool get _isEditing => widget.scenarioId != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _prompt.dispose();
    _realtime.dispose();
    for (final r in _rubric) {
      r.dispose();
    }
    for (final s in _samples) {
      s.dispose();
    }
    super.dispose();
  }

  /// 拆到 part 文件里的扩展无法直接调用受保护的 [State.setState]，统一走这里。
  void _setState(VoidCallback fn) => setState(fn);

  @override
  Widget build(BuildContext context) {
    final hasRow = _original != null;
    final revisionsAsync = _isEditing && hasRow
        ? ref.watch(scenarioRevisionsProvider(widget.scenarioId!))
        : null;

    return GlassScaffold(
      background: const AppBackground(),
      appBar: GlassAppBar(
        // 滚动后内容穿过标题栏时，显示库自带的磨砂遮罩与细分隔线，避免正文与标题重叠。
        surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
        leading: const AppBackButton(fallback: '/scenarios'),
        title: Text(_isEditing ? '编辑场景' : '新建场景', style: AppText.navTitle),
        actions: [
          if (!_loading && !_loadFailed)
            GlassIconButton(
              icon: const Icon(LucideIcons.check, size: 20),
              onPressed: _saving ? null : _save,
              surfaceStyle: GlassSurfaceStyle.solid,
              iconColor: AppPalette.brandDeep,
              semanticLabel: '保存场景',
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: _loading
          ? const Center(child: LoadingView(message: '正在加载场景…'))
          : _loadFailed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ErrorView(
                  message: '场景不存在或已被删除。',
                  onRetry: () => context.pop(),
                  retryLabel: '返回',
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                final left = _buildLeftColumn(hasRow);
                final right = _buildRightColumn(revisionsAsync);
                return PageScroll(
                  maxWidth: 1020,
                  bottomPadding: 64,
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 11, child: left),
                            const SizedBox(width: 20),
                            Expanded(flex: 10, child: right),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [left, const SizedBox(height: 16), right],
                        ),
                );
              },
            ),
    );
  }
}
