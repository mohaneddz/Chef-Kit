import 'package:chefkit/common/constants.dart';
import 'package:flutter/material.dart';

/// Decoration for form fields: a visible outline and a label that stays
/// readable once the field is filled.
InputDecoration outlinedField(
  BuildContext context, {
  String? label,
  String? hint,
  String? helper,
}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: context.mutedText),
  );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    helperText: helper,
    helperMaxLines: 3,
    counterText: '',
    alignLabelWithHint: true,
    labelStyle: TextStyle(color: context.mutedText),
    helperStyle: TextStyle(
      color: context.mutedText,
      fontSize: 13,
      fontWeight: FontWeight.w500,
    ),
    filled: false,
    border: border,
    enabledBorder: border,
    focusedBorder: border.copyWith(
      borderSide: BorderSide(color: context.brandText, width: 2),
    ),
  );
}
