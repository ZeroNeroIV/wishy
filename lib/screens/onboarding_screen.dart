import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/wishy_strings.dart';
import '../models/budget_config.dart';
import '../models/wish_item.dart';
import '../services/wish_planner_service.dart';
import '../services/wishy_controller.dart';
import '../theme/wishy_theme.dart';
import '../widgets/tactile_surface.dart';
import '../widgets/wishy_icons.dart';

/// 4-step guided Material Design 3 onboarding tutorial that lets new users
/// build their real Wishy account, budget rhythm, starter wish(es), and MCP setup
/// instead of starting with dummy demo data.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.controller});
  final WishyController controller;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _totalSteps = 4;

  int _step = 0;
  int _prevStep = 0;
  bool _submitting = false;

  // Step 1: Profile
  late final TextEditingController _nameCtrl;
  String? _nameError;

  // Step 2: Budget rhythm
  late final TextEditingController _amountCtrl;
  late final TextEditingController _unitCtrl;
  late final TextEditingController _customDaysCtrl;
  late BudgetCadence _cadence;
  late PlanningStrategy _strategy;
  String? _budgetError;

  // Step 3: Optional first wish(es)
  final _wishTitleCtrl = TextEditingController();
  final _wishPriceCtrl = TextEditingController();
  WishPriority _wishPriority = WishPriority.high;
  WishCategory _wishCategory = WishCategory.general;
  final List<WishItem> _draftWishes = [];

  // Step 4: Built-in MCP server
  bool _enableMcp = true;
  bool _requireBearer = false;

  @override
  void initState() {
    super.initState();
    final b = widget.controller.budget;
    _nameCtrl = TextEditingController(text: b.userName);
    _amountCtrl = TextEditingController(text: formatCoins(b.amountPerPeriod));
    _unitCtrl = TextEditingController(text: b.unitLabel);
    _customDaysCtrl = TextEditingController(text: '${b.customPeriodDays}');
    _cadence = b.cadence;
    _strategy = b.strategy;
    _enableMcp = true;
    _requireBearer = widget.controller.mcpStatus.authToken != null;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _unitCtrl.dispose();
    _customDaysCtrl.dispose();
    _wishTitleCtrl.dispose();
    _wishPriceCtrl.dispose();
    super.dispose();
  }

  double get _parsedBudgetAmount {
    final v = double.tryParse(_amountCtrl.text.trim());
    return (v != null && v > 0) ? v : 50;
  }

  int get _parsedCustomDays {
    final v = int.tryParse(_customDaysCtrl.text.trim());
    return (v != null && v >= 1 && v <= 365) ? v : 14;
  }

  BudgetConfig get _currentBudgetDraft => BudgetConfig(
        amountPerPeriod: _parsedBudgetAmount,
        cadence: _cadence,
        customPeriodDays: _parsedCustomDays,
        unitLabel: _unitCtrl.text.trim().isNotEmpty
            ? _unitCtrl.text.trim()
            : 'coins',
        strategy: _strategy,
        userName: _nameCtrl.text.trim(),
      );

  void _goToStep(int next) {
    setState(() {
      _prevStep = _step;
      _step = next.clamp(0, _totalSteps - 1);
    });
  }

  void _handleContinue(WishyStrings s) {
    if (_step == 0) {
      if (_nameCtrl.text.trim().isEmpty) {
        setState(() => _nameError = s.onboardNameRequired);
        return;
      }
      setState(() => _nameError = null);
      _goToStep(1);
      return;
    }

    if (_step == 1) {
      final parsed = double.tryParse(_amountCtrl.text.trim());
      if (parsed == null || parsed <= 0) {
        setState(() => _budgetError = s.mustBePositiveError);
        return;
      }
      setState(() => _budgetError = null);
      _goToStep(2);
      return;
    }

    if (_step == 2) {
      // If user filled in a wish in the fields without tapping "Add", capture it cleanly.
      _capturePendingWishIfFilled();
      _goToStep(3);
      return;
    }

    _finishOnboarding();
  }

  void _capturePendingWishIfFilled() {
    final title = _wishTitleCtrl.text.trim();
    final price = double.tryParse(_wishPriceCtrl.text.trim());
    if (title.isEmpty || price == null || price < 0) return;

    final item = WishItem(
      id: 'w_onboard_${DateTime.now().microsecondsSinceEpoch}_${_draftWishes.length}',
      title: title,
      description: '',
      price: price,
      priority: _wishPriority,
      category: _wishCategory,
      createdAt: DateTime.now(),
    );
    setState(() {
      _draftWishes.insert(0, item);
      _wishTitleCtrl.clear();
      _wishPriceCtrl.clear();
    });
  }

  Future<void> _finishOnboarding() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    await widget.controller.completeOnboarding(
      userName: _nameCtrl.text.trim(),
      budgetConfig: _currentBudgetDraft,
      initialWishes: _draftWishes,
      enableMcp: _enableMcp,
      requireBearerToken: _requireBearer,
    );
    if (mounted) {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    final s = context.l10n;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final movingForward = _step >= _prevStep;
    final dirFactor = isRtl ? -1.0 : 1.0;

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: t.isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: t.isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          t.isDark ? Brightness.light : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        backgroundColor: t.canvasBg,
        body: SafeArea(
          child: Column(
            children: [
              // Top bar: Back button + Step progress pills + Quick language toggle
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (_step > 0)
                          TactileSurface(
                            borderRadius: WishyShapes.tile,
                            backgroundColor: t.cardBg,
                            lipColor: t.cardLip,
                            lipHeight: 2,
                            padding: const EdgeInsets.all(7),
                            onTap: () => _goToStep(_step - 1),
                            child: Icon(
                              isRtl
                                  ? Symbols.arrow_forward_rounded
                                  : Symbols.arrow_back_rounded,
                              size: 18,
                              color: context.colors.onSurface,
                            ),
                          )
                        else
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(WishyShapes.tile),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [t.heroTop, t.heroBottom],
                              ),
                            ),
                            child: Center(
                              child: SvgPicture.string(
                                WishySvgs.brandMark,
                                width: 20,
                                height: 20,
                              ),
                            ),
                          ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.stepProgressLabel(_step + 1, _totalSteps),
                            style: context.textStyles.labelLarge?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        // Quick EN <-> AR toggle right in onboarding
                        TactileSurface(
                          borderRadius: WishyShapes.pill,
                          backgroundColor: t.violetContainer,
                          borderColor: Colors.transparent,
                          lipColor: t.cardHighlightLip,
                          lipHeight: 2,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          onTap: () {
                            widget.controller.setLocale(
                              s.isArabic
                                  ? const Locale('en')
                                  : const Locale('ar'),
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Symbols.translate_rounded,
                                size: 15,
                                color: t.onVioletContainer,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                s.isArabic ? 'English' : 'العربية',
                                style: context.textStyles.labelMedium?.copyWith(
                                  color: t.onVioletContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // 4 tactile step pills
                    Row(
                      children: List.generate(_totalSteps, (i) {
                        final active = i <= _step;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: i == _totalSteps - 1 ? 0 : 6,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOutCubic,
                              height: 6,
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(WishyShapes.pill),
                                color: active
                                    ? context.colors.primary
                                    : t.trackBg,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),

              // Animated step viewport (M3 Shared-Axis directional fade)
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    final isIncoming = child.key == ValueKey('step_$_step');
                    final rawX = isIncoming
                        ? (movingForward ? 0.08 : -0.08)
                        : (movingForward ? -0.08 : 0.08);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: Offset(rawX * dirFactor, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: SingleChildScrollView(
                    key: ValueKey('step_$_step'),
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
                    child: switch (_step) {
                      0 => _buildStepWelcome(context),
                      1 => _buildStepBudget(context),
                      2 => _buildStepFirstWish(context),
                      _ => _buildStepMcpAndReady(context),
                    },
                  ),
                ),
              ),

              // Bottom CTA bar
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
                child: Row(
                  children: [
                    if (_step == 2) ...[
                      OutlinedButton(
                        onPressed: () => _goToStep(3),
                        child: Text(s.skipStep),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: FilledButton.icon(
                        onPressed:
                            _submitting ? null : () => _handleContinue(s),
                        icon: Icon(
                          _step == _totalSteps - 1
                              ? Symbols.celebration_rounded
                              : (isRtl
                                  ? Symbols.arrow_back_rounded
                                  : Symbols.arrow_forward_rounded),
                          size: 20,
                        ),
                        label: Text(
                          _step == _totalSteps - 1
                              ? s.startPlanning
                              : s.nextStep,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 1: Welcome & Profile
  // ---------------------------------------------------------------------------
  Widget _buildStepWelcome(BuildContext context) {
    final t = context.wishy;
    final s = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hero violet medallion card
        TactileSurface(
          borderRadius: WishyShapes.hero,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [t.heroTop, t.heroBottom],
          ),
          lipColor: t.heroLip,
          lipHeight: 4,
          shadowColor: t.heroGlow,
          shadowBlur: 24,
          shadowOffsetY: 13,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(WishyShapes.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Symbols.auto_awesome_rounded,
                      size: 14,
                      fill: 1.0,
                      color: Color(0xFFFFD69C),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      s.onboardWelcomeKicker,
                      style: context.textStyles.labelSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const WishCoinIcon(size: 56, animate: true),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.onboardWelcomeTitle,
                          style: context.textStyles.headlineSmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.onboardWelcomeBody,
                          style: context.textStyles.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.90),
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        Text(s.onboardNamePrompt, style: context.textStyles.titleMedium),
        const SizedBox(height: 10),
        TactileSurface(
          borderRadius: WishyShapes.card,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nameCtrl,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                  setState(() {});
                },
                onSubmitted: (_) => _handleContinue(s),
                decoration: InputDecoration(
                  labelText: s.displayNameLabel,
                  hintText: s.onboardNameHint,
                  errorText: _nameError,
                  prefixIcon: const Icon(Symbols.person_rounded, size: 20),
                ),
              ),
              if (_nameCtrl.text.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Symbols.wb_sunny_rounded,
                      size: 17,
                      fill: 1.0,
                      color: context.colors.secondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        s.greetingLine(
                          DateTime.now().hour,
                          _nameCtrl.text.trim(),
                        ),
                        style: context.textStyles.titleSmall?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 14),
        TactileSurface(
          borderRadius: WishyShapes.card,
          backgroundColor: t.mintContainer,
          borderColor: Colors.transparent,
          lipColor: t.mintLip,
          lipHeight: 2.5,
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              const WishCoinIcon(size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.onboardCoinTip,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: t.onMintContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 2: Budget Rhythm
  // ---------------------------------------------------------------------------
  Widget _buildStepBudget(BuildContext context) {
    final t = context.wishy;
    final s = context.l10n;
    const presets = [50.0, 100.0, 250.0, 500.0];
    final draft = _currentBudgetDraft;
    final displayUnit = s.displayUnitLabel(draft.unitLabel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.onboardBudgetTitle, style: context.textStyles.headlineSmall),
        const SizedBox(height: 4),
        Text(s.onboardBudgetBody, style: context.textStyles.bodySmall),
        const SizedBox(height: 16),

        TactileSurface(
          borderRadius: WishyShapes.card,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _amountCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() => _budgetError = null),
                      decoration: InputDecoration(
                        labelText: s.budgetPerPeriodLabel,
                        errorText: _budgetError,
                        suffixIcon: const Padding(
                          padding: EdgeInsets.all(12),
                          child: WishCoinIcon(size: 20),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _unitCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: s.unitLabelField,
                        hintText: s.unitLabelHint,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(s.onboardQuickAmounts, style: context.textStyles.labelMedium),
              const SizedBox(height: 7),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: presets.map((p) {
                  final selected = _parsedBudgetAmount == p;
                  return ChoiceChip(
                    label: Text(formatCoins(p)),
                    selected: selected,
                    shape: const StadiumBorder(),
                    onSelected: (_) {
                      setState(() {
                        _amountCtrl.text = formatCoins(p);
                        _budgetError = null;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Text(s.periodCadence, style: context.textStyles.labelMedium),
              const SizedBox(height: 7),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: BudgetCadence.values.map((c) {
                  return ChoiceChip(
                    label: Text(s.cadenceLabel(c)),
                    selected: _cadence == c,
                    shape: const StadiumBorder(),
                    onSelected: (_) => setState(() => _cadence = c),
                  );
                }).toList(),
              ),
              if (_cadence == BudgetCadence.custom) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _customDaysCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: s.customDaysLabel,
                    hintText: s.customDaysHint,
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 14),
        Text(s.planningStyle, style: context.textStyles.titleSmall),
        const SizedBox(height: 8),
        ...PlanningStrategy.values.map((st) {
          final selected = _strategy == st;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TactileSurface(
              borderRadius: WishyShapes.card,
              backgroundColor: selected ? t.violetContainer : t.cardBg,
              borderColor: selected ? context.colors.primary : t.cardBorder,
              lipColor: selected ? t.cardHighlightLip : t.cardLip,
              lipHeight: 2,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              onTap: () => setState(() => _strategy = st),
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
                        Text(
                          s.strategyLabel(st),
                          style: context.textStyles.titleSmall,
                        ),
                        Text(
                          s.strategyDescription(st),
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
        TactileSurface(
          borderRadius: WishyShapes.card,
          backgroundColor: t.mintContainer,
          borderColor: Colors.transparent,
          lipColor: t.mintLip,
          lipHeight: 2,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                Symbols.calendar_month_rounded,
                size: 20,
                color: t.onMintContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.onboardBudgetExample(
                    formatCoins(draft.amountPerPeriod),
                    displayUnit,
                    s.cadenceSubtitle(draft),
                  ),
                  style: context.textStyles.bodySmall?.copyWith(
                    color: t.onMintContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 3: Add First Wish (with live schedule preview!)
  // ---------------------------------------------------------------------------
  Widget _buildStepFirstWish(BuildContext context) {
    final t = context.wishy;
    final s = context.l10n;
    final draft = _currentBudgetDraft;
    final displayUnit = s.displayUnitLabel(draft.unitLabel);
    final typedPrice = double.tryParse(_wishPriceCtrl.text.trim());
    final canAddDraft =
        _wishTitleCtrl.text.trim().isNotEmpty && typedPrice != null && typedPrice >= 0;

    final periodsEstimate = (typedPrice != null && typedPrice > 0)
        ? (typedPrice <= draft.amountPerPeriod
            ? 1
            : (typedPrice / draft.amountPerPeriod).ceil())
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.onboardFirstWishTitle, style: context.textStyles.headlineSmall),
        const SizedBox(height: 4),
        Text(s.onboardFirstWishBody, style: context.textStyles.bodySmall),
        const SizedBox(height: 16),

        TactileSurface(
          borderRadius: WishyShapes.card,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _wishTitleCtrl,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: s.wishTitleLabel,
                  hintText: s.wishTitleHint,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _wishPriceCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: s.costLabel(displayUnit),
                  hintText: s.costHint,
                  suffixIcon: const Padding(
                    padding: EdgeInsets.all(12),
                    child: WishCoinIcon(size: 20),
                  ),
                ),
              ),
              if (periodsEstimate != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                  decoration: BoxDecoration(
                    color: t.mintContainer,
                    borderRadius: BorderRadius.circular(WishyShapes.card),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Symbols.auto_awesome_rounded,
                        size: 16,
                        fill: 1.0,
                        color: t.onMintContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          periodsEstimate == 1
                              ? s.onboardInstantFit(
                                  formatCoins(typedPrice!),
                                  displayUnit,
                                )
                              : s.onboardMultiPeriodFit(
                                  periodsEstimate,
                                  s.cadenceShortUnit(draft),
                                ),
                          style: context.textStyles.bodySmall?.copyWith(
                            color: t.onMintContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(s.priorityHeader, style: context.textStyles.labelMedium),
              const SizedBox(height: 6),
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
                  selected: {_wishPriority},
                  onSelectionChanged: (set) =>
                      setState(() => _wishPriority = set.first),
                ),
              ),
              const SizedBox(height: 12),
              Text(s.customIconHeader, style: context.textStyles.labelMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: WishCategory.values.map((cat) {
                  final selected = cat == _wishCategory;
                  return GestureDetector(
                    onTap: () => setState(() => _wishCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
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
                            size: 26,
                            iconSize: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            s.categoryLabel(cat),
                            style: context.textStyles.labelSmall?.copyWith(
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
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: canAddDraft ? _capturePendingWishIfFilled : null,
                  icon: const Icon(Symbols.add_rounded, size: 18),
                  label: Text(s.onboardAddWishBtn),
                ),
              ),
            ],
          ),
        ),

        if (_draftWishes.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(s.onboardStarterListTitle, style: context.textStyles.titleSmall),
          const SizedBox(height: 8),
          ..._draftWishes.map((w) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TactileSurface(
                borderRadius: WishyShapes.card,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    WishCategoryTile(
                      category: w.category,
                      size: 36,
                      iconSize: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(w.title, style: context.textStyles.titleSmall),
                          Text(
                            s.priorityBadgeText(w.priority),
                            style: context.textStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    CoinPillBadge(amountText: formatCoins(w.price)),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => setState(
                        () => _draftWishes.removeWhere((x) => x.id == w.id),
                      ),
                      icon: Icon(
                        Symbols.close_rounded,
                        size: 18,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 4: Built-in MCP Server & Account Summary
  // ---------------------------------------------------------------------------
  Widget _buildStepMcpAndReady(BuildContext context) {
    final t = context.wishy;
    final s = context.l10n;
    final draft = _currentBudgetDraft;
    final displayUnit = s.displayUnitLabel(draft.unitLabel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.onboardMcpTitle, style: context.textStyles.headlineSmall),
        const SizedBox(height: 4),
        Text(s.onboardMcpBody, style: context.textStyles.bodySmall),
        const SizedBox(height: 16),

        TactileSurface(
          borderRadius: WishyShapes.card,
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: t.violetContainer,
                      borderRadius: BorderRadius.circular(WishyShapes.tile),
                    ),
                    child: Icon(
                      Symbols.hub_rounded,
                      size: 22,
                      color: t.onVioletContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.onboardEnableMcp,
                          style: context.textStyles.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.onboardEnableMcpSub,
                          style: context.textStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _enableMcp,
                    onChanged: (v) => setState(() => _enableMcp = v),
                  ),
                ],
              ),
              if (_enableMcp) ...[
                const Divider(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.requireBearerToken,
                            style: context.textStyles.labelLarge,
                          ),
                          Text(
                            s.sharedWifiHint,
                            style: context.textStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _requireBearer,
                      onChanged: (v) => setState(() => _requireBearer = v),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 18),
        Text(s.onboardReadySummary, style: context.textStyles.titleSmall),
        const SizedBox(height: 8),

        TactileSurface(
          borderRadius: WishyShapes.hero,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [t.heroTop, t.heroBottom],
          ),
          lipColor: t.heroLip,
          lipHeight: 4,
          shadowColor: t.heroGlow,
          shadowBlur: 22,
          shadowOffsetY: 12,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const WishyAvatarBadge(size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _nameCtrl.text.trim().isNotEmpty
                              ? _nameCtrl.text.trim()
                              : s.appTitle,
                          style: context.textStyles.titleLarge?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${formatCoins(draft.amountPerPeriod)} $displayUnit · ${s.cadenceSubtitle(draft)} · ${s.strategyLabel(draft.strategy)}',
                          style: context.textStyles.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.90),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(WishyShapes.card),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Symbols.check_circle_rounded,
                      size: 18,
                      fill: 1.0,
                      color: Color(0xFFCDEEDC),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.onboardWishesReadyCount(
                          _draftWishes.length +
                              widget.controller.activeWishes.length,
                        ),
                        style: context.textStyles.bodySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
