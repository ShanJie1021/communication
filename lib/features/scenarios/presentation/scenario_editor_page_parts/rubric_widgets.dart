part of '../scenario_editor_page.dart';

class _RubricDraft {
  _RubricDraft({String name = '', String weight = '20', String hint = ''})
    : name = TextEditingController(text: name),
      weight = TextEditingController(text: weight),
      hint = TextEditingController(text: hint);

  final TextEditingController name;
  final TextEditingController weight;
  final TextEditingController hint;

  void dispose() {
    name.dispose();
    weight.dispose();
    hint.dispose();
  }
}

class _RubricEditor extends StatelessWidget {
  const _RubricEditor({
    super.key,
    required this.index,
    required this.draft,
    required this.accent,
    required this.percent,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
  });

  final int index;
  final _RubricDraft draft;
  final Color accent;
  final int percent;
  final bool canRemove;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return GlassWell(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 12),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppPalette.ink.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.inkSoft,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppTextField(
                  controller: draft.name,
                  hint: '维度名称，如：逻辑结构',
                  onChanged: (_) => onChanged(),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 62,
                child: AppTextField(
                  controller: draft.weight,
                  hint: '权重',
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  onChanged: (_) => onChanged(),
                ),
              ),
              IconButton(
                tooltip: '删除维度',
                onPressed: canRemove ? onRemove : null,
                icon: const Icon(
                  LucideIcons.trash2,
                  size: 17,
                  color: AppPalette.inkFaint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: AppTextField(
                  controller: draft.hint,
                  hint: '评分说明（选填），会注入到 {{rubric_list}}',
                  textInputAction: TextInputAction.done,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: TagPill(
                  label: '占比 $percent%',
                  color: accent,
                  dense: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
