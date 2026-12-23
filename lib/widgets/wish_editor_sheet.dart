import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/wishy_strings.dart';
import '../models/wish_item.dart';
import '../services/wish_planner_service.dart';
import '../services/wishy_controller.dart';
import '../theme/wishy_theme.dart';
import 'tactile_surface.dart';
import 'wishy_icons.dart';

/// Material 3 modal bottom sheet to create or edit a wishlist item.
Future<void> showWishEditorSheet(
  BuildContext context, {
  required WishyController controller,
  WishItem? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _WishEditorSheet(
      controller: controller,
      existing: existing,
    ),
  );
}

class _WishEditorSheet extends StatefulWidget {
  const _WishEditorSheet({
    required this.controller,
    this.existing,
  });

  final WishyController controller;
  final WishItem? existing;

  @override
  State<_WishEditorSheet> createState() => _WishEditorSheetState();
}

class _WishEditorSheetState extends State<_WishEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late WishPriority _priority;
  late WishCategory _category;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _priceCtrl = TextEditingController(
      text: e != null ? formatCoins(e.price) : '',
    );
    _priority = e?.priority ?? WishPriority.high;
    _category = e?.category ?? WishCategory.general;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;

    if (_isEditing) {
      widget.controller.updateWish(
        id: widget.existing!.id,
        title: _titleCtrl.text,
        description: _descCtrl.text,
        price: price,
        priority: _priority,
        category: _category,
      );
    } else {
      widget.controller.addWish(
        title: _titleCtrl.text,
        description: _descCtrl.text,
        price: price,
        priority: _priority,
        category: _category,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    final s = context.l10n;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final unit = s.displayUnitLabel(widget.controller.budget.unitLabel);

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + bottomInset),
      child: TactileSurface(
        borderRadius: WishyShapes.sheet,
        backgroundColor: t.cardBg,
        lipColor: t.cardLip,
        lipHeight: 3,
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: context.colors.outlineVariant,
                      borderRadius: BorderRadius.circular(WishyShapes.pill),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Text(
                      _isEditing ? s.editWish : s.newWish,
                      style: context.textStyles.headlineSmall,
                    ),
                    const Spacer(),
                    if (_isEditing)
                      IconButton(
                        tooltip: s.deleteWishTooltip,
                        onPressed: () {
                          widget.controller.deleteWish(widget.existing!.id);
                          Navigator.of(context).pop();
                        },
                        icon: Icon(
                          Symbols.delete_rounded,
                          color: context.colors.error,
                        ),
                      ),
                    IconButton(
                      tooltip: s.closeTooltip,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Symbols.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: s.wishTitleLabel,
                    hintText: s.wishTitleHint,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? s.enterTitleError : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: s.costLabel(unit),
                    hintText: s.costHint,
                    suffixIcon: const Padding(
                      padding: EdgeInsets.all(12),
                      child: WishCoinIcon(size: 20),
                    ),
                  ),
                  validator: (v) {
                    final parsed = double.tryParse((v ?? '').trim());
                    if (parsed == null || parsed < 0) {
                      return s.enterValidNumber;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: s.notesLabel,
                    hintText: s.notesHint,
                  ),
                ),
                const SizedBox(height: 16),
                Text(s.priorityHeader, style: context.textStyles.titleSmall),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<WishPriority>(
                    showSelectedIcon: false,
                    segments: WishPriority.values
                        .map(
                          (p) => ButtonSegment<WishPriority>(
                            value: p,
                            label: Text(s.priorityLabel(p)),
                          ),
                        )
                        .toList(),
                    selected: {_priority},
                    onSelectionChanged: (set) =>
                        setState(() => _priority = set.first),
                  ),
                ),
                const SizedBox(height: 16),
                Text(s.customIconHeader, style: context.textStyles.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: WishCategory.values.map((cat) {
                    final selected = cat == _category;
                    return GestureDetector(
                      onTap: () => setState(() => _category = cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? t.violetContainer : t.chipBg,
                          borderRadius: BorderRadius.circular(WishyShapes.card),
                          border: Border.all(
                            color: selected
                                ? context.colors.primary
                                : t.cardBorder,
                            width: selected ? 1.6 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            WishCategoryTile(
                              category: cat,
                              size: 28,
                              iconSize: 20,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              s.categoryLabel(cat),
                              style: context.textStyles.labelMedium?.copyWith(
                                color: selected
                                    ? t.onVioletContainer
                                    : context.colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: Icon(
                      _isEditing ? Symbols.check_rounded : Symbols.add_rounded,
                    ),
                    label: Text(_isEditing ? s.saveChanges : s.addToWishlist),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
