import 'package:flutter/material.dart';

import '../models/budget_config.dart';
import '../models/wish_item.dart';

/// Strongly-typed bilingual localization catalog for Wishy (English & Arabic).
class WishyStrings {
  const WishyStrings(this.locale);

  final Locale locale;

  bool get isArabic => locale.languageCode == 'ar';

  static WishyStrings of(BuildContext context) {
    return Localizations.of<WishyStrings>(context, WishyStrings) ??
        const WishyStrings(Locale('en'));
  }

  static const LocalizationsDelegate<WishyStrings> delegate =
      _WishyStringsDelegate();

  static const supportedLocales = [
    Locale('en'),
    Locale('ar'),
  ];

  // App & Navigation
  String get appTitle => isArabic ? 'ويشي' : 'Wishy';
  String get navHome => isArabic ? 'الرئيسية' : 'Home';
  String get navWishes => isArabic ? 'الأمنيات' : 'Wishes';
  String get navPlan => isArabic ? 'الخطة' : 'Plan';
  String get navYou => isArabic ? 'حسابي' : 'You';
  String get addNewWishTooltip => isArabic ? 'إضافة أمنية جديدة' : 'Add a new wish';

  // Greetings & Home
  String greetingForHour(int hour) {
    if (isArabic) {
      if (hour < 12) return 'صباح الخير';
      if (hour < 18) return 'مساء الخير';
      return 'مساء النور';
    }
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  String greetingLine(int hour, String name) =>
      isArabic ? '${greetingForHour(hour)}، $name' : '${greetingForHour(hour)}, $name';

  String get homeSubtitle => isArabic
      ? 'إنجازك الصغير القادم صار أقرب.'
      : 'Your next little win is getting closer.';

  String thisPeriodPlanHeader(BudgetConfig budget) {
    if (isArabic) {
      return switch (budget.cadence) {
        BudgetCadence.daily => 'خطة اليوم',
        BudgetCadence.weekly => 'خطة هذا الأسبوع',
        BudgetCadence.monthly => 'خطة هذا الشهر',
        BudgetCadence.yearly => 'خطة هذه السنة',
        BudgetCadence.custom => 'خطة هذه الفترة',
      };
    }
    return 'THIS ${budget.cadenceShortUnit.toUpperCase()}\'S PLAN';
  }

  String displayUnitLabel(String rawUnit) {
    if (isArabic && rawUnit.trim().toLowerCase() == 'coins') {
      return 'عملة';
    }
    return rawUnit;
  }

  String cadenceShortUnit(BudgetConfig budget) {
    if (!isArabic) return budget.cadenceShortUnit;
    return switch (budget.cadence) {
      BudgetCadence.daily => 'يوم',
      BudgetCadence.weekly => 'أسبوع',
      BudgetCadence.monthly => 'شهر',
      BudgetCadence.yearly => 'سنة',
      BudgetCadence.custom => '${budget.customPeriodDays} يوم',
    };
  }

  String cadenceLabel(BudgetCadence cadence) {
    if (!isArabic) return cadence.label;
    return switch (cadence) {
      BudgetCadence.daily => 'يومي',
      BudgetCadence.weekly => 'أسبوعي',
      BudgetCadence.monthly => 'شهري',
      BudgetCadence.yearly => 'سنوي',
      BudgetCadence.custom => 'مخصص',
    };
  }

  String cadenceSubtitle(BudgetConfig budget) {
    if (!isArabic) return budget.cadenceSubtitle;
    if (budget.cadence == BudgetCadence.custom) {
      return 'كل ${budget.customPeriodDays} يوم';
    }
    return cadenceLabel(budget.cadence);
  }

  String strategyLabel(PlanningStrategy strategy) {
    if (!isArabic) return strategy.label;
    return switch (strategy) {
      PlanningStrategy.balancedPack => 'تعبئة ذكية',
      PlanningStrategy.priorityFirst => 'الأولوية أولاً',
      PlanningStrategy.quickWins => 'إنجازات سريعة',
    };
  }

  String strategyDescription(PlanningStrategy strategy) {
    if (!isArabic) return strategy.description;
    return switch (strategy) {
      PlanningStrategy.balancedPack =>
        'يحترم الأولوية مع دمج الأمنيات الأصغر في المساحة المتبقية',
      PlanningStrategy.priorityFirst =>
        'يموّل الأمنيات الأعلى أولوية بالترتيب الصارم أولاً',
      PlanningStrategy.quickWins =>
        'ينجز الأمنيات الأسهل والأقل تكلفة أولاً لبناء الزخم',
    };
  }

  String priorityLabel(WishPriority priority) {
    if (!isArabic) return priority.label;
    return switch (priority) {
      WishPriority.high => 'عالية',
      WishPriority.medium => 'متوسطة',
      WishPriority.low => 'منخفضة',
    };
  }

  String priorityBadgeText(WishPriority priority) {
    if (!isArabic) return '${priority.label} priority';
    return 'أولوية ${priorityLabel(priority)}';
  }

  String categoryLabel(WishCategory category) {
    if (!isArabic) return category.label;
    return switch (category) {
      WishCategory.audio => 'صوتيات',
      WishCategory.home => 'المنزل والنباتات',
      WishCategory.outdoors => 'الهواء الطلق',
      WishCategory.travel => 'السفر',
      WishCategory.creative => 'إبداع',
      WishCategory.smallJoys => 'لحظات جميلة',
      WishCategory.tech => 'تقنية ومكتب',
      WishCategory.general => 'عام',
    };
  }

  String sortModeLabel(WishSortMode mode) {
    if (!isArabic) return mode.label;
    return switch (mode) {
      WishSortMode.priority => 'الأولوية',
      WishSortMode.easiest => 'الأسهل',
      WishSortMode.priceLow => 'الأقل',
      WishSortMode.priceHigh => 'الأعلى',
      WishSortMode.mcpAdded => 'MCP',
    };
  }

  String plannedAmount(String amount) =>
      isArabic ? 'مخطط: $amount' : '$amount planned';
  String leftAmount(String amount) =>
      isArabic ? 'متبقي: $amount' : '$amount left';
  String get comingUp => isArabic ? 'القادم قريباً' : 'Coming up';
  String get seePlan => isArabic ? 'عرض الخطة' : 'See plan';
  String get homeEmptyWishes => isArabic
      ? 'قائمة أمنياتك فارغة! اضغط + لإضافة أمنية أو دع وكيل ذكاء اصطناعي يضيفها عبر MCP.'
      : 'Your wishlist is clear! Tap + to add a wish or let an AI agent add one via MCP.';
  String get yourProgress => isArabic ? 'تقدمك' : 'Your progress';
  String get viewAll => isArabic ? 'عرض الكل' : 'View all';

  String onTrackMessage({
    required int count,
    required BudgetConfig budget,
    required String formattedBudget,
  }) {
    final unit = displayUnitLabel(budget.unitLabel);
    final periodUnit = cadenceShortUnit(budget);
    if (isArabic) {
      final wishWord = count == 1
          ? 'أمنية واحدة'
          : count == 2
              ? 'أمنيتين'
              : '$count أمنيات';
      return 'أنت على المسار لتحقيق $wishWord هذا الـ$periodUnit ضمن ميزانية $formattedBudget $unit.';
    }
    return 'On track for $count ${count == 1 ? 'wish' : 'wishes'} this $periodUnit within your $formattedBudget-$unit plan.';
  }

  String buildingMomentumMessage(String? targetTitle) {
    if (isArabic) {
      return 'تبني رصيدك نحو "${targetTitle ?? 'أمنيتك القادمة'}" — تقدم ثابت ومريح.';
    }
    return 'Building momentum toward "${targetTitle ?? 'your next wish'}" — steady savings ahead.';
  }

  // Wishes Screen
  String get yourWishesTitle => isArabic ? 'أمنياتك' : 'Your wishes';
  String wishesSubtitle(int activeCount) => isArabic
      ? '$activeCount نشطة · رتّب حسب الأولوية أو السهولة أو التكلفة'
      : '$activeCount active · Rank by priority, ease, or cost';
  String get searchHint =>
      isArabic ? 'ابحث في الأمنيات أو الفئات...' : 'Search wishes or categories...';
  String get noMatchingWishes =>
      isArabic ? 'لا توجد أمنيات مطابقة' : 'No matching wishes yet';
  String get noMatchingWishesHint => isArabic
      ? 'اضغط + لإضافة أمنيتك، أو اربط وكيل ذكاء اصطناعي عبر خادم MCP المدمج.'
      : 'Tap + to add your own wish, or connect an AI agent via the built-in MCP server.';
  String get acquiredLabel => isArabic ? 'تم تحقيقها' : 'Acquired';
  String get gotIt => isArabic ? 'حققتها' : 'Got it';
  String get restore => isArabic ? 'استعادة' : 'Restore';
  String wishFulfilledSnack(String title) =>
      isArabic ? 'تم تحقيق الأمنية: "$title"!' : 'Wish fulfilled: "$title"!';
  String showCompletedWishes(int count) {
    if (isArabic) {
      return count == 1
          ? 'عرض أمنية مكتملة واحدة'
          : 'عرض $count أمنيات مكتملة';
    }
    return 'Show $count completed ${count == 1 ? 'wish' : 'wishes'}';
  }

  // Plan Screen
  String get yourWishPlanTitle => isArabic ? 'خطة أمنياتك' : 'Your wish plan';
  String get planSubtitle => isArabic
      ? 'مسار مرن ومقسّم بوضوح على ميزانيتك.'
      : 'A flexible path, split across your budget.';
  String get noActiveWishes => isArabic ? 'لا توجد أمنيات نشطة' : 'No active wishes';
  String savingFor(String title) =>
      isArabic ? 'الادخار لأجل $title' : 'Saving for $title';
  String get bufferPeriod => isArabic ? 'فترة ادخار' : 'Buffer period';
  String carryingForward(String amount, String unit) => isArabic
      ? 'ترحيل $amount $unit إلى الفترة القادمة'
      : 'Carrying $amount $unit into the next period';
  String carriesForwardWithTarget(String amount, String unit, String? target) {
    if (isArabic) {
      final suffix = target != null ? ' نحو $target' : '';
      return 'يرحّل $amount $unit للفترة القادمة$suffix';
    }
    final suffix = target != null ? ' toward $target' : '';
    return 'Carries $amount $unit forward$suffix';
  }

  // You & MCP Screen
  String get youAndMcpTitle => isArabic ? 'حسابي و MCP' : 'You & MCP';
  String get youAndMcpSubtitle => isArabic
      ? 'إيقاع الميزانية، المظهر، اللغة وخادم وكلاء الذكاء الاصطناعي.'
      : 'Budget rhythm, appearance, language & built-in AI agent server.';
  String get budgetRhythm => isArabic ? 'إيقاع الميزانية' : 'Budget rhythm';
  String strategyTapToCustomize(String strategy) => isArabic
      ? 'الاستراتيجية: $strategy · اضغط للتخصيص'
      : 'Strategy: $strategy · Tap to customize';
  String get appearance => isArabic ? 'المظهر' : 'Appearance';
  String get themeAuto => isArabic ? 'تلقائي' : 'Auto';
  String get themeLight => isArabic ? 'فاتح' : 'Light';
  String get themeDark => isArabic ? 'داكن' : 'Dark';
  String get language => isArabic ? 'اللغة' : 'Language';
  String get langAuto => isArabic ? 'تلقائي' : 'Auto';
  String get builtInMcpServer =>
      isArabic ? 'خادم MCP المدمج' : 'Built-in MCP Server';
  String get statusLive => isArabic ? 'يعمل' : 'Live';
  String get statusStopped => isArabic ? 'متوقف' : 'Stopped';
  String get connectAgentsTitle => isArabic
      ? 'اربط Antigravity و Codex و Gemini و Claude'
      : 'Connect Antigravity, Codex, Gemini, Claude';
  String get enableMcpHint => isArabic
      ? 'فعّل الخادم لاستقبال أوامر MCP JSON-RPC 2.0'
      : 'Enable to accept MCP JSON-RPC 2.0 tool calls';
  String get copyUrl => isArabic ? 'نسخ الرابط' : 'Copy URL';
  String get copyJson => isArabic ? 'نسخ JSON' : 'Copy JSON';
  String get mcpEndpointLabel => isArabic ? 'رابط خادم MCP' : 'MCP endpoint URL';
  String get mcpJsonLabel => isArabic ? 'إعداد JSON لـ MCP' : 'MCP JSON config';
  String copiedSnack(String label) =>
      isArabic ? 'تم نسخ $label إلى الحافظة' : 'Copied $label to clipboard';
  String get requireBearerToken =>
      isArabic ? 'تفعيل رمز الحماية (Bearer token)' : 'Require Bearer token';
  String tokenValue(String token) =>
      isArabic ? 'الرمز: $token' : 'Token: $token';
  String get sharedWifiHint => isArabic
      ? 'موصى به على شبكات Wi-Fi المشتركة'
      : 'Recommended on shared Wi-Fi networks';
  String get exposedToolsNote => isArabic
      ? 'الأدوات المتاحة: add_wish · list_wishes · update_wish · delete_wish · get_budget_plan · update_budget'
      : 'Exposed tools: add_wish · list_wishes · update_wish · delete_wish · get_budget_plan · update_budget';
  String get agentActivityLog =>
      isArabic ? 'سجل نشاط الوكلاء' : 'Agent activity log';

  // Wish Editor Sheet
  String get editWish => isArabic ? 'تعديل الأمنية' : 'Edit wish';
  String get newWish => isArabic ? 'أمنية جديدة' : 'New wish';
  String get deleteWishTooltip => isArabic ? 'حذف الأمنية' : 'Delete wish';
  String get closeTooltip => isArabic ? 'إغلاق' : 'Close';
  String get wishTitleLabel =>
      isArabic ? 'ماذا تتمنى؟' : 'What do you wish for?';
  String get wishTitleHint =>
      isArabic ? 'مثال: لوحة مفاتيح ميكانيكية' : 'e.g. Mechanical keyboard';
  String get enterTitleError =>
      isArabic ? 'أدخل عنواناً للأمنية' : 'Enter a title';
  String costLabel(String unit) =>
      isArabic ? 'التكلفة ($unit)' : 'Cost ($unit)';
  String get costHint => isArabic ? 'مثال: 25' : 'e.g. 25';
  String get enterValidNumber =>
      isArabic ? 'أدخل رقماً صحيحاً' : 'Enter a valid number';
  String get notesLabel =>
      isArabic ? 'ملاحظات أو تفاصيل (اختياري)' : 'Notes or details (optional)';
  String get notesHint => isArabic
      ? 'لماذا تهمك، اللون، الموديل، أو رابط...'
      : 'Why it matters, color, model, or link...';
  String get priorityHeader => isArabic ? 'الأولوية' : 'Priority';
  String get customIconHeader => isArabic ? 'أيقونة مخصصة' : 'Custom icon';
  String get saveChanges => isArabic ? 'حفظ التغييرات' : 'Save changes';
  String get addToWishlist =>
      isArabic ? 'إضافة إلى قائمة الأمنيات' : 'Add to wishlist';

  // Budget Editor Sheet
  String get budgetPerPeriodLabel =>
      isArabic ? 'الميزانية لكل فترة' : 'Budget per period';
  String get mustBePositiveError =>
      isArabic ? 'يجب أن يكون أكبر من 0' : 'Must be > 0';
  String get unitLabelField => isArabic ? 'اسم الوحدة' : 'Unit label';
  String get unitLabelHint => isArabic ? 'عملة' : 'coins';
  String get periodCadence => isArabic ? 'تكرار الفترة' : 'Period cadence';
  String get customDaysLabel =>
      isArabic ? 'مدة الفترة المخصصة (بالأيام)' : 'Custom period length (days)';
  String get customDaysHint => isArabic ? 'مثال: 14' : 'e.g. 14';
  String get customDaysError =>
      isArabic ? 'أدخل من 1 إلى 365 يوماً' : 'Enter 1 to 365 days';
  String get planningStyle => isArabic ? 'أسلوب التخطيط' : 'Planning style';
  String get displayNameLabel => isArabic ? 'اسمك المعروض' : 'Your display name';
  String get displayNameHint => isArabic ? 'مايا' : 'Maya';
  String get updatePlan => isArabic ? 'تحديث الخطة' : 'Update plan';

  // Guided Onboarding Flow
  String stepProgressLabel(int current, int total) =>
      isArabic ? 'الخطوة $current من $total' : 'Step $current of $total';
  String get nextStep => isArabic ? 'التالي' : 'Continue';
  String get backStep => isArabic ? 'رجوع' : 'Back';
  String get skipStep => isArabic ? 'تخطي' : 'Skip';
  String get startPlanning =>
      isArabic ? 'ابدأ التخطيط مع ويشي' : 'Start planning with Wishy';

  // Step 1: Welcome & Profile
  String get onboardWelcomeKicker =>
      isArabic ? 'أمنياتك، بخطة هادئة' : 'A little joy, with a plan';
  String get onboardWelcomeTitle =>
      isArabic ? 'لنبنِ مساحة أمنياتك' : 'Build your Wishy space';
  String get onboardWelcomeBody => isArabic
      ? 'ويشي يحوّل ما تتمناه إلى خطة مرنة ومريحة بدون قيود عملات — نستخدم عملة ويشي الموحدة لتخطط بوحدتك الخاصة.'
      : 'Wishy turns someday wishes into a calm, flexible timeline using one universal Wish Coin — no currency lock-in.';
  String get onboardNamePrompt =>
      isArabic ? 'ما الاسم الذي تحب أن نناديك به؟' : 'What should we call you?';
  String get onboardNameHint => isArabic ? 'مثال: أمين' : 'e.g. Alex';
  String get onboardNameRequired =>
      isArabic ? 'أدخل اسمك للمتابعة' : 'Enter your name to continue';
  String get onboardCoinTip => isArabic
      ? 'عملة ويشي رمز موحّد لقيمتك الشخصية — سواء كانت ديناراً أو دولاراً أو نقاطاً.'
      : 'The Wish Coin represents your own personal unit — dinars, dollars, or points.';

  // Step 2: Budget Rhythm
  String get onboardBudgetTitle =>
      isArabic ? 'حدّد إيقاع ميزانيتك' : 'Set your budget rhythm';
  String get onboardBudgetBody => isArabic
      ? 'أدخل المبلغ الذي يمكنك تخصيصه في كل فترة. سيجمع ويشي الأمنيات الصغيرة معاً ويؤجل الكبيرة تلقائياً عبر الفترات.'
      : 'Choose how much you can set aside each period. Wishy packs smaller wishes together and carries savings forward for bigger goals.';
  String get onboardQuickAmounts =>
      isArabic ? 'قيم سريعة' : 'Quick amounts';
  String onboardBudgetExample(String amount, String unit, String cadence) =>
      isArabic
          ? 'مثال: بميزانية $amount $unit ($cadence)، تتجمع أمنيات صغيرة في نفس الفترة بينما تتوزع الأمنيات الأكبر بسلاسة.'
          : 'Example: with $amount $unit ($cadence), smaller wishes group in one period while bigger ones accumulate smoothly.';

  // Step 3: First Wish
  String get onboardFirstWishTitle =>
      isArabic ? 'أضف أول أمنية لك' : 'Add your first wish';
  String get onboardFirstWishBody => isArabic
      ? 'جرّب إضافة شيء واحد تتطلع إليه الآن لترى كيف يضعه ويشي على جدولك فوراً — أو تخطّ هذه الخطوة وأضفه لاحقاً.'
      : 'Add one thing you are looking forward to and see how Wishy schedules it right away — or skip and add wishes anytime.';
  String get onboardAddWishBtn =>
      isArabic ? 'إضافة إلى قائمتي' : 'Add to my starter list';
  String get onboardStarterListTitle =>
      isArabic ? 'أمنياتك الجاهزة' : 'Your starter wishes';
  String onboardInstantFit(String formattedPrice, String unit) => isArabic
      ? 'مناسب فوراً! تكلفة $formattedPrice $unit تدخل ضمن فترتك الأولى.'
      : 'Fits right now! $formattedPrice $unit lands in your very first period.';
  String onboardMultiPeriodFit(int periods, String cadenceUnit) => isArabic
      ? 'يحتاج ادخاراً عبر $periods فترات ($cadenceUnit) ضمن ميزانيتك.'
      : 'Saves smoothly across $periods ${cadenceUnit}s within your budget.';

  // Step 4: Built-in MCP & Ready
  String get onboardMcpTitle =>
      isArabic ? 'وكلاء الذكاء الاصطناعي عبر MCP' : 'Connect AI agents via MCP';
  String get onboardMcpBody => isArabic
      ? 'يحتوي ويشي على خادم MCP مدمج يتيح لوكلاء مثل Antigravity و Codex و Gemini و Claude إضافة الأمنيات بأسعارها وأولوياتها مباشرة إلى تطبيقك.'
      : 'Wishy includes a built-in local MCP server so agents like Antigravity, Codex, Gemini, and Claude can add wishes with prices and priorities straight to your app.';
  String get onboardEnableMcp =>
      isArabic ? 'تشغيل خادم MCP المدمج' : 'Enable built-in MCP server';
  String get onboardEnableMcpSub => isArabic
      ? 'يمكنك تعديله أو إيقافه لاحقاً من تبويب حسابي'
      : 'You can toggle or copy the JSON config anytime in You';
  String get onboardReadySummary =>
      isArabic ? 'ملخص حسابك الجاهز' : 'Your account summary';
  String onboardWishesReadyCount(int count) {
    if (isArabic) {
      if (count == 0) return 'قائمة نظيفة جاهزة لأول أمنية';
      return count == 1 ? 'أمنية واحدة جاهزة في الخطة' : '$count أمنيات جاهزة في الخطة';
    }
    if (count == 0) return 'Clean slate ready for your first wish';
    return '$count ${count == 1 ? 'wish' : 'wishes'} ready in your plan';
  }
  String get replaySetupTutorial =>
      isArabic ? 'إعادة جولة الإعداد الترحيبية' : 'Replay setup tutorial';
  String get replaySetupSubtitle => isArabic
      ? 'راجع خطوات الميزانية وربط MCP بدون حذف أمنياتك'
      : 'Walk through the setup guide without erasing your wishes';
}

class _WishyStringsDelegate extends LocalizationsDelegate<WishyStrings> {
  const _WishyStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'ar';

  @override
  Future<WishyStrings> load(Locale locale) async => WishyStrings(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<WishyStrings> old) => false;
}

extension WishyL10nContext on BuildContext {
  WishyStrings get l10n => WishyStrings.of(this);
}
