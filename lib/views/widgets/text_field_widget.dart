import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class TextFieldWidget extends StatefulWidget {
  const TextFieldWidget({
    super.key,
    required this.controller,
    required this.hintText,
    this.trailingIcon,
    this.isPassword = false,
    this.errorText,
    this.textColor = Colors.white,
    this.hintColor = Colors.white,
    this.fillColor,
    this.borderColor = Colors.white,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData? trailingIcon;
  final bool isPassword;
  final String? errorText;
  final Color textColor;
  final Color hintColor;
  final Color? fillColor;
  final Color borderColor;

  @override
  State<TextFieldWidget> createState() => _TextFieldWidgetState();
}

class _TextFieldWidgetState extends State<TextFieldWidget> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.isPassword ? _obscure : false,
      cursorColor: widget.textColor,
      style: TextStyle(
        color: widget.textColor,
        fontSize: 16,
        fontFamily: "LeagueSpartan",
      ),
      decoration: InputDecoration(
        fillColor: widget.fillColor ?? Colors.white.withOpacity(0.15),
        filled: true,
        contentPadding: const EdgeInsets.all(17),
        hintText: widget.hintText,
        hintStyle: TextStyle(
          color: widget.hintColor,
          fontSize: 16,
          fontFamily: "LeagueSpartan",
        ),
        errorText: widget.errorText,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: widget.borderColor, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: widget.borderColor, width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(
            color: AppColors.red600.withOpacity(0.5),
            width: 2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: AppColors.red600, width: 2.2),
        ),
        errorStyle: TextStyle(
          color: context.brandText,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        suffixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: widget.isPassword
              ? IconButton(
                  tooltip: _obscure
                      ? AppLocalizations.of(context)!.showPassword
                      : AppLocalizations.of(context)!.hidePassword,
                  icon: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                    color: context.brandText,
                    size: 22,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                )
              : Icon(widget.trailingIcon, color: context.brandText, size: 22),
        ),
      ),
    );
  }
}
