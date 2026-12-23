import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../models/budget_config.dart';
import '../services/wish_planner_service.dart';
import '../services/wishy_controller.dart';
import '../theme/wishy_theme.dart';
import 'tactile_surface.dart';
import 'wishy_icons.dart';

/// Material 3 modal bottom sheet for configuring budget amount, cadence
/// (daily, weekly, monthly, yearly, or custom N-day period), value unit, and strategy.
Future<void> showBudgetEditorSheet(
  BuildContext context, {
  required WishyController controller,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _BudgetEditorSheet(controller: controller),
  );
}

class _BudgetEditorSheet extends StatefulWidget {
  const _BudgetEditorSheet({required this.controller});
  final WishyController controller;

  @override
  State<_BudgetEditorSheet> createState() => _BudgetEditorSheetState();
}

class _BudgetEditorSheetState extends State<_BudgetEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountCtrl;
  late final TextEditingController _customDaysCtrl;
  late final TextEditingController _unitCtrl;
  late final TextEditingController _nameCtrl;
  late BudgetCadence _cadence;
  late PlanningStrategy _strategy;

  @override
  void initState() {
    super.initState();
    final b = widget.controller.budget;
    _amountCtrl = TextEditingController(text: formatCoins(b.amountPerPeriod));
    _customDaysCtrl = TextEditingController(text: '${b.customPeriodDays}');
    _unitCtrl = TextEditingController(text: b.unitLabel);
    _nameCtrl = TextEditingController(text: b.userName);
    _cadence = b.cadence;
    _strategy = b.strategy;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _customDaysCtrl.dispose();
    _unitCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 50;
    final customDays = int.tryParse(_customDaysCtrl.text.trim()) ?? 14;
    widget.controller.updateBudget(
      amountPerPeriod: amount,
      cadence: _cadence,
      customPeriodDays: customDays.clamp(1, 365),
      unitLabel: _unitCtrl.text.trim(),
      strategy: _strategy,
      userName: _nameCtrl.text.trim(),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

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
                    Text('Budget rhythm', style: context.textStyles.headlineSmall),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Symbols.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: _amountCtrl,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Budget per period',
                          suffixIcon: Padding(
                            padding: EdgeInsets.all(12),
                            child: WishCoinIcon(size: 20),
                          ),
                        ),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').trim());
                          if (n == null || n <= 0) return 'Must be > 0';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _unitCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Unit label',
                          hintText: 'coins',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('Period cadence', style: context.textStyles.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: BudgetCadence.values.map((c) {
                    final selected = c == _cadence;
                    return ChoiceChip(
                      label: Text(c.label),
                      selected: selected,
                      shape: const StadiumBorder(),
                      onSelected: (_) => setState(() => _cadence = c),
                    );
                  }).toList(),
                ),
                if (_cadence == BudgetCadence.custom) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _customDaysCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Custom period length (days)',
                      hintText: 'e.g. 14',
                    ),
                    validator: (v) {
                      final d = int.tryParse((v ?? '').trim());
                      if (d == null || d < 1 || d > 365) {
                        return 'Enter 1 to 365 days';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 14),
                Text('Planning style', style: context.textStyles.titleSmall),
                const SizedBox(height: 8),
                ...PlanningStrategy.values.map((s) {
                  final selected = s == _strategy;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TactileSurface(
                      borderRadius: WishyShapes.card,
                      backgroundColor: selected ? t.violetContainer : t.cardBg,
                      borderColor:
                          selected ? context.colors.primary : t.cardBorder,
                      lipColor: selected ? t.cardHighlightLip : t.cardLip,
                      lipHeight: 2,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      onTap: () => setState(() => _strategy = s),
                      child: Row(
                        children: [
                          Icon(
                            selected
                                ? Symbols.radio_button_checked_rounded
                                : Symbols.radio_button_unchecked_rounded,
                            size: 20,
                            color: selected
                                ? context.colors.primary
                                : context.colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.label, style: context.textStyles.titleSmall),
                                Text(
                                  s.description,
                                  style: context.textStyles.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Your display name',
                    hintText: 'Maya',
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Symbols.check_rounded),
                    label: const Text('Update plan'),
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
