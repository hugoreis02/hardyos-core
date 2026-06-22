import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../colors/hardyos_colors.dart';
import '../spacing/hardyos_spacing.dart';
import '../typography/hardyos_typography.dart';

/// Campo de texto padronizado do HardyOS.
///
/// Suporta label, hint, ícones, validação e tema consistente.
class HardyOsTextField extends StatelessWidget {
  const HardyOsTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autovalidateMode,
    this.focusNode,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final AutovalidateMode? autovalidateMode;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: HardyOsTypography.body.copyWith(
              fontWeight: FontWeight.w500,
              color: enabled
                  ? HardyOsColors.textPrimary
                  : HardyOsColors.textDisabled,
            ),
          ),
          const SizedBox(height: HardyOsSpacing.xs),
        ],
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          obscureText: obscureText,
          enabled: enabled,
          readOnly: readOnly,
          maxLines: maxLines,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          autovalidateMode: autovalidateMode,
          style: HardyOsTypography.body.copyWith(
            color: enabled
                ? HardyOsColors.textPrimary
                : HardyOsColors.textDisabled,
          ),
          cursorColor: HardyOsColors.primary,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }
}
