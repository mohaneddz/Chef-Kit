import 'package:chefkit/blocs/fridge_scanner/fridge_scanner_cubit.dart';
import 'package:chefkit/blocs/fridge_scanner/fridge_scanner_state.dart';
import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/inventory/fridge_spatial_overlay.dart';
import 'package:chefkit/views/widgets/inventory/ingredient_card.dart';
import 'package:chefkit/views/widgets/inventory/ingredient_picker.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The labelled photo and, under it, the same items as a checklist.
class FridgeScanReview extends StatefulWidget {
  final FridgeScannerState state;
  final VoidCallback onNewPhoto;

  const FridgeScanReview({
    super.key,
    required this.state,
    required this.onNewPhoto,
  });

  @override
  State<FridgeScanReview> createState() => _FridgeScanReviewState();
}

class _FridgeScanReviewState extends State<FridgeScanReview> {
  final _rows = <String, GlobalKey>{};

  FridgeScannerCubit get _scanner => context.read<FridgeScannerCubit>();

  void _showInList(String id) {
    _scanner.focus(id);
    final row = _rows[id]?.currentContext;
    if (row == null) return;
    Scrollable.ensureVisible(
      row,
      alignment: 0.3,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
    );
  }

  Future<void> _correct(DetectedIngredient item) async {
    final chosen = await pickIngredient(context, _scanner.catalog);
    if (chosen != null && mounted) _scanner.correct(item.id, chosen);
  }

  Future<void> _addMissing() async {
    final chosen = await pickIngredient(context, _scanner.catalog);
    if (chosen != null && mounted) _scanner.addMissing(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = widget.state;
    final lang = context.read<InventoryBloc>().state.currentLang;
    if (state.detections.isEmpty) {
      return StateMessage(
        icon: Icons.image_search,
        title: l10n.scannerEmptyTitle,
        message: l10n.scannerEmptyMessage,
        actionLabel: l10n.scannerRetake,
        onAction: widget.onNewPhoto,
        otherActions: {l10n.scannerAddMissing: _addMissing},
      );
    }

    final count = state.selected.length;
    return Column(
      children: [
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: FridgeSpatialOverlay(
              photo: state.photo!,
              detections: state.detections,
              focusedId: state.focusedId,
              lang: lang,
              onTapLabel: _showInList,
            ),
          ),
        ),
        Expanded(
          flex: 6,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    l10n.scannerFound(state.detections.length),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  state.isSample
                      ? l10n.scannerSampleNotice
                      : l10n.scannerReviewHint,
                  style: TextStyle(color: context.mutedText),
                ),
                for (final item in state.detections)
                  _ReviewRow(
                    key: _rows.putIfAbsent(item.id, GlobalKey.new),
                    item: item,
                    lang: lang,
                    isFocused: item.id == state.focusedId,
                    onTap: item.canToggle
                        ? () => _scanner.toggle(item.id)
                        : item.isOwned
                        ? () => _scanner.focus(item.id)
                        : () => _correct(item),
                    onCorrect: () => _correct(item),
                  ),
                TextButton.icon(
                  onPressed: _addMissing,
                  style: TextButton.styleFrom(
                    foregroundColor: context.brandText,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.scannerAddMissing),
                ),
              ],
            ),
          ),
        ),
        Material(
          color: context.cardSurface,
          elevation: 8,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              spacing: 12,
              children: [
                IconButton.outlined(
                  tooltip: l10n.scannerRetake,
                  onPressed: widget.onNewPhoto,
                  constraints: const BoxConstraints.tightFor(
                    width: 52,
                    height: 52,
                  ),
                  icon: const Icon(Icons.replay),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: count == 0 ? null : _scanner.confirm,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: Text(
                      count == 0
                          ? l10n.scannerNothingSelected
                          : l10n.scannerAddCount(count),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  final DetectedIngredient item;
  final String lang;
  final bool isFocused;
  final VoidCallback onTap;
  final VoidCallback onCorrect;

  const _ReviewRow({
    super.key,
    required this.item,
    required this.lang,
    required this.isFocused,
    required this.onTap,
    required this.onCorrect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = item.nameIn(lang);
    final warning = context.isDarkTheme
        ? const Color(0xFFFFB35C)
        : const Color(0xFF9A4B00);
    final (status, color) = switch (item) {
      DetectedIngredient(isOwned: true) => (
        l10n.scannerOwned,
        context.mutedText,
      ),
      DetectedIngredient(ingredient: null) => (l10n.scannerUnknown, warning),
      DetectedIngredient(isAddedByUser: true) => (
        l10n.scannerAddedByYou,
        context.mutedText,
      ),
      DetectedIngredient(isCertain: false) => (l10n.scannerCheck, warning),
      _ => (l10n.scannerSeen, context.ownedText),
    };
    return Material(
      color: context.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isFocused
            ? BorderSide(color: context.brandText, width: 2)
            : BorderSide(color: Theme.of(context).dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              checked: item.canToggle ? item.isSelected : null,
              button: !item.canToggle,
              label: '$name, $status',
              excludeSemantics: true,
              onTap: onTap,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 0, 8),
                  child: Row(
                    spacing: 12,
                    children: [
                      Icon(
                        item.isOwned
                            ? Icons.kitchen_outlined
                            : item.ingredient == null
                            ? Icons.help_outline
                            : item.isSelected
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: item.isSelected ? context.ownedText : color,
                      ),
                      SizedBox.square(
                        dimension: 40,
                        child: IngredientPicture(
                          item.ingredient?['imageUrl'] ?? 'emoji:❔',
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              status,
                              style: TextStyle(fontSize: 13, color: color),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (!item.isOwned)
            IconButton(
              tooltip: l10n.scannerChange(name),
              onPressed: onCorrect,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 56),
              icon: Icon(Icons.edit_outlined, color: context.mutedText),
            ),
        ],
      ),
    );
  }
}
