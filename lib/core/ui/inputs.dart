import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// 带标签与提示的表单项容器。
class FieldLabel extends StatelessWidget {
  const FieldLabel({super.key, required this.label, this.hint, this.trailing});

  final String label;
  final String? hint;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.ink,
                    ),
                  ),
                  if (hint != null)
                    TextSpan(
                      text: '  $hint',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppPalette.inkFaint,
                      ),
                    ),
                ],
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// 玻璃输入框：单行走 [GlassTextField]，多行走 [GlassTextArea]（均为 liquid_glass_widgets 组件）。
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    this.hint,
    this.onChanged,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.enabled = true,
    this.prefixIcon,
    this.suffix,
    this.textInputAction,
    this.onSubmitted,
    this.autofocus = false,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final bool enabled;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final multiline = !obscureText && (maxLines == null || maxLines! > 1);
    final textStyle = AppText.body.copyWith(
      height: 1.45,
      color: enabled ? AppPalette.ink : AppPalette.inkFaint,
    );
    final placeholderStyle = AppText.bodySoft.copyWith(
      color: AppPalette.inkFaint,
      height: 1.45,
    );
    if (multiline) {
      return GlassTextArea(
        controller: controller,
        placeholder: hint,
        enabled: enabled,
        minLines: minLines ?? 2,
        maxLines: maxLines ?? 4,
        maxLength: maxLength,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        autofocus: autofocus,
        inputFormatters: inputFormatters,
        textStyle: textStyle,
        placeholderStyle: placeholderStyle,
        padding: const EdgeInsets.all(16),
        shape: const LiquidRoundedRectangle(borderRadius: 16),
      );
    }
    return GlassTextField(
      controller: controller,
      placeholder: hint,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: 1,
      maxLength: maxLength,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      inputFormatters: inputFormatters,
      prefixIcon: prefixIcon == null
          ? null
          : Icon(prefixIcon, size: 18, color: AppPalette.inkFaint),
      suffixIcon: suffix,
      textStyle: textStyle,
      placeholderStyle: placeholderStyle,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      height: 48,
      shape: const LiquidRoundedRectangle(borderRadius: 16),
    );
  }
}
