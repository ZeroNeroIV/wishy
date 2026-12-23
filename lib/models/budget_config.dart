enum BudgetCadence {
  daily('Daily', 'day', 1),
  weekly('Weekly', 'week', 7),
  monthly('Monthly', 'month', 30),
  yearly('Yearly', 'year', 365),
  custom('Custom', 'period', 14);

  const BudgetCadence(this.label, this.unitSingular, this.defaultDays);
  final String label;
  final String unitSingular;
  final int defaultDays;

  static BudgetCadence fromString(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'daily':
      case 'day':
        return BudgetCadence.daily;
      case 'weekly':
      case 'week':
        return BudgetCadence.weekly;
      case 'yearly':
      case 'annual':
      case 'year':
        return BudgetCadence.yearly;
      case 'custom':
        return BudgetCadence.custom;
      case 'monthly':
      case 'month':
      default:
        return BudgetCadence.monthly;
    }
  }
}

enum PlanningStrategy {
  balancedPack(
    'Smart Pack',
    'Respects priority while packing smaller wishes into spare room',
  ),
  priorityFirst(
    'Strict Priority',
    'Funds highest-priority wishes strictly in order first',
  ),
  quickWins(
    'Quick Wins',
    'Clears the easiest affordable wishes first to build momentum',
  );

  const PlanningStrategy(this.label, this.description);
  final String label;
  final String description;

  static PlanningStrategy fromString(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'priorityfirst':
      case 'priority_first':
      case 'strict':
        return PlanningStrategy.priorityFirst;
      case 'quickwins':
      case 'quick_wins':
      case 'easiest':
        return PlanningStrategy.quickWins;
      case 'balancedpack':
      case 'balanced_pack':
      default:
        return PlanningStrategy.balancedPack;
    }
  }
}

class BudgetConfig {
  const BudgetConfig({
    this.amountPerPeriod = 50,
    this.cadence = BudgetCadence.monthly,
    this.customPeriodDays = 14,
    this.unitLabel = 'coins',
    this.strategy = PlanningStrategy.balancedPack,
    this.userName = 'Maya',
  });

  final double amountPerPeriod;
  final BudgetCadence cadence;
  final int customPeriodDays;
  final String unitLabel;
  final PlanningStrategy strategy;
  final String userName;

  String get cadenceShortUnit {
    if (cadence == BudgetCadence.custom) {
      return '${customPeriodDays}d';
    }
    return cadence.unitSingular;
  }

  String get cadenceSubtitle {
    if (cadence == BudgetCadence.custom) {
      return 'Every $customPeriodDays days';
    }
    return cadence.label;
  }

  BudgetConfig copyWith({
    double? amountPerPeriod,
    BudgetCadence? cadence,
    int? customPeriodDays,
    String? unitLabel,
    PlanningStrategy? strategy,
    String? userName,
  }) {
    return BudgetConfig(
      amountPerPeriod: amountPerPeriod ?? this.amountPerPeriod,
      cadence: cadence ?? this.cadence,
      customPeriodDays: customPeriodDays ?? this.customPeriodDays,
      unitLabel: unitLabel ?? this.unitLabel,
      strategy: strategy ?? this.strategy,
      userName: userName ?? this.userName,
    );
  }

  Map<String, dynamic> toJson() => {
        'amountPerPeriod': amountPerPeriod,
        'cadence': cadence.name,
        'customPeriodDays': customPeriodDays,
        'unitLabel': unitLabel,
        'strategy': strategy.name,
        'userName': userName,
      };

  factory BudgetConfig.fromJson(Map<String, dynamic> json) {
    return BudgetConfig(
      amountPerPeriod: (json['amountPerPeriod'] as num?)?.toDouble() ?? 50,
      cadence: BudgetCadence.fromString(json['cadence']?.toString()),
      customPeriodDays: (json['customPeriodDays'] as num?)?.toInt() ?? 14,
      unitLabel: (json['unitLabel'] as String?)?.trim().isNotEmpty == true
          ? (json['unitLabel'] as String).trim()
          : 'coins',
      strategy: PlanningStrategy.fromString(json['strategy']?.toString()),
      userName: (json['userName'] as String?)?.trim().isNotEmpty == true
          ? (json['userName'] as String).trim()
          : 'Maya',
    );
  }
}
