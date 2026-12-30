import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// The app's search field. With [onTap] it acts as a button that opens search.
class SearchBarWidget extends StatefulWidget {
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;

  const SearchBarWidget({
    super.key,
    required this.hintText,
    this.onChanged,
    this.onTap,
  });

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isButton = widget.onTap != null;
    return Material(
      color: context.cardSurface,
      elevation: context.isDarkTheme ? 0 : 3,
      shadowColor: AppColors.warmShadow,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: TextField(
        controller: _controller,
        readOnly: isButton,
        onTap: widget.onTap,
        textInputAction: TextInputAction.search,
        onChanged: (value) {
          widget.onChanged?.call(value);
          setState(() {});
        },
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintMaxLines: 2,
          hintStyle: TextStyle(color: context.mutedText),
          filled: false,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          prefixIcon: Icon(Icons.search, color: context.brandText),
          suffixIcon: _controller.text.isEmpty
              ? null
              : IconButton(
                  onPressed: _clear,
                  tooltip: AppLocalizations.of(context)!.clearSearch,
                  icon: Icon(Icons.close, color: context.mutedText),
                ),
        ),
      ),
    );
  }
}
