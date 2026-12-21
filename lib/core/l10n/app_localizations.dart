import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import 'ckb_fallback_localizations.dart';

/// Application localization strings for English (`en`), Kurdish Sorani (`ckb`),
/// and Arabic (`ar`).
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('ckb'),
    Locale('ar'),
  ];

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    AppLocalizationsDelegate(),
    CkbMaterialLocalizationsDelegate(),
    CkbWidgetsLocalizationsDelegate(),
    CkbCupertinoLocalizationsDelegate(),
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizations(Locale('en'));
  }

  String get languageCode => locale.languageCode;
  bool get isKurdish => languageCode == 'ckb';
  bool get isArabic => languageCode == 'ar';
  bool get isRtl => isKurdish || isArabic;

  String _pick({required String en, required String ckb, required String ar}) {
    return switch (languageCode) {
      'ckb' => ckb,
      'ar' => ar,
      _ => en,
    };
  }

  // App & Navigation
  String get appName => 'SpendWise';
  String get navHome => _pick(en: 'Home', ckb: 'سەرەکی', ar: 'الرئيسية');
  String get navStats => _pick(en: 'Stats', ckb: 'ئامارەکان', ar: 'الإحصائيات');
  String get navBudget => _pick(en: 'Budget', ckb: 'بودجە', ar: 'الميزانية');
  String get navSettings =>
      _pick(en: 'Settings', ckb: 'ڕێکخستنەکان', ar: 'الإعدادات');
  String get addExpenseTooltip =>
      _pick(en: 'Add expense', ckb: 'زیادکردنی خەرجی', ar: 'إضافة مصروف');

  // Common actions
  String get save => _pick(en: 'Save', ckb: 'خەزنکردن', ar: 'حفظ');
  String get cancel => _pick(en: 'Cancel', ckb: 'هەڵوەشاندنەوە', ar: 'إلغاء');
  String get undo => _pick(en: 'Undo', ckb: 'گەڕاندنەوە', ar: 'تراجع');
  String get change => _pick(en: 'Change', ckb: 'گۆڕین', ar: 'تغيير');
  String get clear => _pick(en: 'Clear', ckb: 'پاککردنەوە', ar: 'مسح');
  String get reset => _pick(en: 'Reset', ckb: 'سفرکردنەوە', ar: 'إعادة تعيين');
  String get all => _pick(en: 'All', ckb: 'هەمووی', ar: 'الكل');
  String get manage => _pick(en: 'Manage', ckb: 'بەڕێوەبردن', ar: 'إدارة');

  // Month switcher & dates
  String get previousMonthTooltip =>
      _pick(en: 'Previous month', ckb: 'مانگی پێشوو', ar: 'الشهر السابق');
  String get nextMonthTooltip =>
      _pick(en: 'Next month', ckb: 'مانگی داهاتوو', ar: 'الشهر التالي');
  String get today => _pick(en: 'Today', ckb: 'ئەمڕۆ', ar: 'اليوم');
  String get yesterday => _pick(en: 'Yesterday', ckb: 'دوێنێ', ar: 'أمس');

  // Home screen & summary
  String get searchAndFilterTooltip =>
      _pick(en: 'Search & Filter', ckb: 'گەڕان و پاڵاوتن', ar: 'بحث وتصفية');
  String get noExpensesThisMonth => _pick(
    en: 'No expenses this month',
    ckb: 'هیچ خەرجییەک بۆ ئەم مانگە نییە',
    ar: 'لا توجد مصروفات هذا الشهر',
  );
  String tapPlusToLog(String monthYear) => _pick(
    en: 'Tap + to log your first expense for $monthYear.',
    ckb: 'بۆ تۆمارکردنی یەکەم خەرجی بۆ $monthYear دەست بنێ بە +.',
    ar: 'اضغط على + لتسجيل أول مصروف لشهر $monthYear.',
  );
  String get addExpense =>
      _pick(en: 'Add Expense', ckb: 'زیادکردنی خەرجی', ar: 'إضافة مصروف');
  String get editExpense => _pick(
    en: 'Edit Expense',
    ckb: 'دەستکاریکردنی خەرجی',
    ar: 'تعديل المصروف',
  );
  String get saveExpense =>
      _pick(en: 'Save Expense', ckb: 'خەزنکردنی خەرجی', ar: 'حفظ المصروف');
  String get updateExpense => _pick(
    en: 'Update Expense',
    ckb: 'نوێکردنەوەی خەرجی',
    ar: 'تحديث المصروف',
  );
  String get totalSpent =>
      _pick(en: 'Total Spent', ckb: 'کۆی خەرجی', ar: 'إجمالي المصروفات');
  String expenseCountLabel(int count) => _pick(
    en: '$count ${count == 1 ? 'expense' : 'expenses'}',
    ckb: '$count خەرجی',
    ar: '$count ${count == 1 ? 'مصروف' : 'مصروفات'}',
  );
  String itemCountLabel(int count) => _pick(
    en: '$count ${count == 1 ? 'item' : 'items'}',
    ckb: '$count دانە',
    ar: '$count ${count == 1 ? 'عنصر' : 'عناصر'}',
  );
  String vsLastMonthValue(String signedPercent) => _pick(
    en: '$signedPercent vs last month',
    ckb: '$signedPercent بەراورد بە مانگی پێشوو',
    ar: '$signedPercent مقارنة بالشهر الماضي',
  );
  String budgetLine(String limitFormatted, String percentText) => _pick(
    en: 'Budget: $limitFormatted ($percentText% used)',
    ckb: 'بودجە: $limitFormatted ($percentText% بەکارهاتووە)',
    ar: 'الميزانية: $limitFormatted (مستخدم $percentText%)',
  );
  String deletedItem(String title) => _pick(
    en: 'Deleted "$title"',
    ckb: '"$title" سڕایەوە',
    ar: 'تم حذف "$title"',
  );

  // Budget alerts
  String get monthlyBudgetLabel => _pick(
    en: 'Monthly Budget',
    ckb: 'بودجەی مانگانە',
    ar: 'الميزانية الشهرية',
  );
  String get budgetExceeded => _pick(
    en: 'Budget Exceeded',
    ckb: 'بودجە تێپەڕێنرا',
    ar: 'تم تجاوز الميزانية',
  );
  String get budgetAlert => _pick(
    en: 'Budget Alert',
    ckb: 'ئاگادارکردنەوەی بودجە',
    ar: 'تنبيه الميزانية',
  );
  String budgetUsedLine(String label, String percentText) => _pick(
    en: '$label: $percentText% of budget used',
    ckb: '$label: $percentText% لە بودجە بەکارهاتووە',
    ar: '$label: تم استخدام $percentText% من الميزانية',
  );

  // Add/Edit expense form & validators
  String get amountLabel => _pick(en: 'Amount', ckb: 'بڕی پارە', ar: 'المبلغ');
  String get titleLabel => _pick(en: 'Title', ckb: 'ناونیشان', ar: 'العنوان');
  String get titleHint => _pick(
    en: 'e.g. Groceries, Coffee, Bus Pass',
    ckb: 'بۆ نموونە: پێداویستی، قاوە، کرێی گواستنەوە',
    ar: 'مثال: بقالة، قهوة، مواصلات',
  );
  String get dateLabel => _pick(en: 'Date', ckb: 'بەروار', ar: 'التاريخ');
  String get noteOptionalLabel => _pick(
    en: 'Note (optional)',
    ckb: 'تێبینی (ئارەزوومەندانە)',
    ar: 'ملاحظة (اختياري)',
  );
  String get categoryLabel => _pick(en: 'Category', ckb: 'هاوپۆل', ar: 'الفئة');

  // Validators
  String get amountRequired => _pick(
    en: 'Amount is required',
    ckb: 'بڕی پارە پێویستە',
    ar: 'المبلغ مطلوب',
  );
  String get enterValidNumber => _pick(
    en: 'Enter a valid number',
    ckb: 'ژمارەیەکی دروست بنووسە',
    ar: 'أدخل رقماً صحيحاً',
  );
  String get amountGreaterThanZero => _pick(
    en: 'Amount must be greater than 0',
    ckb: 'بڕی پارە دەبێت لە 0 زیاتر بێت',
    ar: 'يجب أن يكون المبلغ أكبر من 0',
  );
  String amountExceedsMax(String maxText) => _pick(
    en: 'Amount cannot exceed $maxText',
    ckb: 'بڕی پارە نابێت لە $maxText زیاتر بێت',
    ar: 'لا يمكن أن يتجاوز المبلغ $maxText',
  );
  String get titleRequired => _pick(
    en: 'Title is required',
    ckb: 'ناونیشان پێویستە',
    ar: 'العنوان مطلوب',
  );
  String titleExceedsMax(int max) => _pick(
    en: 'Title cannot exceed $max characters',
    ckb: 'ناونیشان نابێت لە $max پیت زیاتر بێت',
    ar: 'لا يمكن أن يتجاوز العنوان $max حرفاً',
  );
  String noteExceedsMax(int max) => _pick(
    en: 'Note cannot exceed $max characters',
    ckb: 'تێبینی نابێت لە $max پیت زیاتر بێت',
    ar: 'لا يمكن أن تتجاوز الملاحظة $max حرفاً',
  );
  String get selectCategoryError => _pick(
    en: 'Please select a category',
    ckb: 'تکایە هاوپۆلێک هەڵبژێرە',
    ar: 'يرجى اختيار فئة',
  );
  String get categoryNameRequired => _pick(
    en: 'Category name is required',
    ckb: 'ناوی هاوپۆل پێویستە',
    ar: 'اسم الفئة مطلوب',
  );
  String categoryNameExceedsMax(int max) => _pick(
    en: 'Name cannot exceed $max characters',
    ckb: 'ناو نابێت لە $max پیت زیاتر بێت',
    ar: 'لا يمكن أن يتجاوز الاسم $max حرفاً',
  );
  String get budgetRequired => _pick(
    en: 'Budget amount is required',
    ckb: 'بڕی بودجە پێویستە',
    ar: 'مبلغ الميزانية مطلوب',
  );
  String get budgetNegative => _pick(
    en: 'Budget cannot be negative',
    ckb: 'بودجە نابێت سالب بێت',
    ar: 'لا يمكن أن تكون الميزانية سالبة',
  );
  String budgetExceedsMax(String maxText) => _pick(
    en: 'Budget cannot exceed $maxText',
    ckb: 'بودجە نابێت لە $maxText زیاتر بێت',
    ar: 'لا يمكن أن تتجاوز الميزانية $maxText',
  );

  // All expenses / search
  String get allExpenses =>
      _pick(en: 'All Expenses', ckb: 'هەموو خەرجییەکان', ar: 'جميع المصروفات');
  String get searchHint => _pick(
    en: 'Search title or note...',
    ckb: 'گەڕان بەدوای ناونیشان یان تێبینی...',
    ar: 'ابحث في العنوان أو الملاحظة...',
  );
  String get allCategories =>
      _pick(en: 'All categories', ckb: 'هەموو هاوپۆلەکان', ar: 'جميع الفئات');
  String get datesButton =>
      _pick(en: 'Dates', ckb: 'بەروارەکان', ar: 'التواريخ');
  String get sortByLabel => _pick(en: 'Sort by', ckb: 'ڕیزکردن', ar: 'الترتيب');
  String sortTypeLabel(String key) => switch (key) {
    'dateDesc' => _pick(
      en: 'Newest first',
      ckb: 'نوێترین سەرەتا',
      ar: 'الأحدث أولاً',
    ),
    'dateAsc' => _pick(
      en: 'Oldest first',
      ckb: 'کۆنترین سەرەتا',
      ar: 'الأقدم أولاً',
    ),
    'amountDesc' => _pick(
      en: 'Highest amount',
      ckb: 'زۆرترین بڕ',
      ar: 'الأعلى مبلغاً',
    ),
    'amountAsc' => _pick(
      en: 'Lowest amount',
      ckb: 'کەمترین بڕ',
      ar: 'الأقل مبلغاً',
    ),
    'titleAsc' => _pick(
      en: 'Title (A–Z)',
      ckb: 'ناونیشان (A–Z)',
      ar: 'العنوان (أ–ي)',
    ),
    _ => key,
  };
  String matchingCount(int count) => _pick(
    en: '$count matching',
    ckb: '$count ئەنجام',
    ar: '$count نتيجة مطابقة',
  );
  String get noMatchingExpenses => _pick(
    en: 'No matching expenses',
    ckb: 'هیچ خەرجییەک نەدۆزرایەوە',
    ar: 'لا توجد مصروفات مطابقة',
  );
  String get tryAdjustingFilters => _pick(
    en: 'Try adjusting your search or filter criteria.',
    ckb: 'هەوڵ بدە مەرجەکانی گەڕان یان پاڵاوتن بگۆڕیت.',
    ar: 'حاول تعديل معايير البحث أو التصفية.',
  );

  // Statistics
  String get statistics =>
      _pick(en: 'Statistics', ckb: 'ئامارەکان', ar: 'الإحصائيات');
  String get monthlySpending => _pick(
    en: 'Monthly Spending',
    ckb: 'خەرجیی مانگانە',
    ar: 'الإنفاق الشهري',
  );
  String deltaVsLastMonthShort(String signedPercent) => _pick(
    en: '$signedPercent vs last mo',
    ckb: '$signedPercent بەراورد بە پێشوو',
    ar: '$signedPercent عن الشهر الماضي',
  );
  String get transactionsLabel =>
      _pick(en: 'Transactions', ckb: 'مامەڵەکان', ar: 'المعاملات');
  String get dailyAvgLabel =>
      _pick(en: 'Daily Avg', ckb: 'تێکڕای ڕۆژانە', ar: 'المتوسط اليومي');
  String get avgPerItemLabel =>
      _pick(en: 'Avg / Item', ckb: 'تێکڕای خەرجی', ar: 'متوسط المصروف');
  String get budgetUtilization => _pick(
    en: 'Budget Utilization',
    ckb: 'بەکارهێنانی بودجە',
    ar: 'استخدام الميزانية',
  );
  String budgetStatusExceeded(String pct) => _pick(
    en: 'Exceeded ($pct%)',
    ckb: 'تێپەڕیوە ($pct%)',
    ar: 'متجاوز ($pct%)',
  );
  String budgetStatusWarning(String pct) => _pick(
    en: 'Warning ($pct%)',
    ckb: 'ئاگاداری ($pct%)',
    ar: 'تحذير ($pct%)',
  );
  String budgetStatusOnTrack(String pct) => _pick(
    en: 'On Track ($pct%)',
    ckb: 'لەسەر ڕێڕەو ($pct%)',
    ar: 'ضمن المسار ($pct%)',
  );
  String limitLine(String formatted) => _pick(
    en: 'Limit: $formatted',
    ckb: 'سنوور: $formatted',
    ar: 'الحد: $formatted',
  );
  String get monthForecast =>
      _pick(en: 'Month Forecast', ckb: 'پێشبینیی مانگ', ar: 'توقع نهاية الشهر');
  String get projectedMonthEnd => _pick(
    en: 'Projected month-end',
    ckb: 'خەمڵاندنی کۆتایی مانگ',
    ar: 'التوقع لنهاية الشهر',
  );
  String get safeDailySpend => _pick(
    en: 'Safe Daily Spend',
    ckb: 'خەرجیی ڕۆژانەی سەلامەت',
    ar: 'الإنفاق اليومي الآمن',
  );
  String get noBudget =>
      _pick(en: 'No budget', ckb: 'بودجە نییە', ar: 'لا توجد ميزانية');
  String perDay(String formatted) =>
      _pick(en: '$formatted/day', ckb: '$formatted/ڕۆژ', ar: '$formatted/يوم');
  String get setMonthlyBudgetHint => _pick(
    en: 'Set a monthly budget',
    ckb: 'بودجەیەکی مانگانە دابنێ',
    ar: 'حدد ميزانية شهرية',
  );
  String get remainingAllowance => _pick(
    en: 'Remaining allowance',
    ckb: 'بودجەی ماوە بۆ ڕۆژێک',
    ar: 'المسموح به يومياً',
  );
  String get vsLastMonth => _pick(
    en: 'vs Last Month',
    ckb: 'بەراورد بە مانگی پێشوو',
    ar: 'مقارنة بالشهر الماضي',
  );
  String get noPriorData => _pick(
    en: 'No prior data',
    ckb: 'داتای پێشوو نییە',
    ar: 'لا توجد بيانات سابقة',
  );
  String get needsPriorMonth => _pick(
    en: 'Needs prior month',
    ckb: 'پێویستی بە مانگی پێشووە',
    ar: 'يتطلب بيانات الشهر السابق',
  );
  String get lowerThanLastMonth => _pick(
    en: 'Lower than last month',
    ckb: 'کەمتر لە مانگی پێشوو',
    ar: 'أقل من الشهر الماضي',
  );
  String get higherThanLastMonth => _pick(
    en: 'Higher than last month',
    ckb: 'زیاتر لە مانگی پێشوو',
    ar: 'أعلى من الشهر الماضي',
  );
  String get topCategory =>
      _pick(en: 'Top Category', ckb: 'زۆرترین هاوپۆل', ar: 'أعلى فئة');
  String get noData =>
      _pick(en: 'No data', ckb: 'داتا نییە', ar: 'لا توجد بيانات');
  String get addExpensesToSeeLeader => _pick(
    en: 'Add expenses to see leader',
    ckb: 'خەرجی زیاد بکە بۆ بینین',
    ar: 'أضف مصروفات لعرض الأعلى',
  );
  String get noSpendingDataYet => _pick(
    en: 'No spending data yet',
    ckb: 'هێشتا داتای خەرجی نییە',
    ar: 'لا توجد بيانات إنفاق بعد',
  );
  String get noSpendingDataSubtitle => _pick(
    en: 'Add expenses for this month to see spending trends, charts, and category shares.',
    ckb: 'خەرجی بۆ ئەم مانگە زیاد بکە بۆ بینینی ئاراستە و هێڵکاری و بەشی هاوپۆلەکان.',
    ar: 'أضف مصروفات لهذا الشهر لعرض اتجاهات الإنفاق والرسوم البيانية ونسب الفئات.',
  );
  String get dailySpendingTrend => _pick(
    en: 'Daily Spending Trend',
    ckb: 'ئاراستەی خەرجیی ڕۆژانە',
    ar: 'اتجاه الإنفاق اليومي',
  );
  String get noDailyActivity => _pick(
    en: 'No daily activity recorded',
    ckb: 'هیچ چالاکییەکی ڕۆژانە تۆمار نەکراوە',
    ar: 'لم يتم تسجيل نشاط يومي',
  );
  String dayInspectionLine({
    required bool isSelected,
    required int day,
    required String formattedAmount,
    required int count,
  }) {
    final prefix = isSelected
        ? _pick(en: 'Selected', ckb: 'هەڵبژێردراو', ar: 'المحدد')
        : _pick(en: 'Peak', ckb: 'لوتکە', ar: 'الذروة');
    final dayLabel = _pick(en: 'Day $day', ckb: 'ڕۆژی $day', ar: 'اليوم $day');
    return '$prefix: $dayLabel • $formattedAmount (${itemCountLabel(count)})';
  }

  String get spendingShare =>
      _pick(en: 'Spending Share', ckb: 'بەشی خەرجییەکان', ar: 'توزيع الإنفاق');
  String get dailyBreakdownTitle => _pick(
    en: 'Spending by Day',
    ckb: 'خەرجی بەپێی ڕۆژەکان',
    ar: 'الإنفاق حسب الأيام',
  );
  String get activeDaysOnly =>
      _pick(en: 'Active Days', ckb: 'ڕۆژە چالاکەکان', ar: 'الأيام النشطة');
  String get allDaysOfMonth =>
      _pick(en: 'All Days', ckb: 'هەموو ڕۆژەکان', ar: 'كل الأيام');
  String get noSpendingDay =>
      _pick(en: 'No spending', ckb: 'خەرجی نییە', ar: 'لا يوجد إنفاق');
  String get totalLabel => _pick(en: 'Total', ckb: 'کۆی گشتی', ar: 'الإجمالي');
  String categoryCountLabel(int count) => _pick(
    en: '$count ${count == 1 ? 'category' : 'categories'}',
    ckb: '$count هاوپۆل',
    ar: '$count ${count == 1 ? 'فئة' : 'فئات'}',
  );
  String get categoryBreakdown => _pick(
    en: 'Category Breakdown',
    ckb: 'دابەشبوونی هاوپۆلەکان',
    ar: 'تفصيل الفئات',
  );
  String itemCountWithAvg(int count, String avgFormatted) => _pick(
    en: '${itemCountLabel(count)} • Avg $avgFormatted',
    ckb: '${itemCountLabel(count)} • تێکڕا $avgFormatted',
    ar: '${itemCountLabel(count)} • المتوسط $avgFormatted',
  );

  // Budgets screen
  String get budgets => _pick(en: 'Budgets', ckb: 'بودجەکان', ar: 'الميزانيات');
  String get overallMonthlyLimit => _pick(
    en: 'Overall Monthly Limit',
    ckb: 'سنووری گشتیی مانگانە',
    ar: 'الحد الشهري العام',
  );
  String get overallMonthlyBudget => _pick(
    en: 'Overall Monthly Budget',
    ckb: 'بودجەی گشتیی مانگانە',
    ar: 'الميزانية الشهرية العامة',
  );
  String get categoryBudgets => _pick(
    en: 'Category Budgets',
    ckb: 'بودجەی هاوپۆلەکان',
    ar: 'ميزانيات الفئات',
  );
  String categoryBudgetTitle(String categoryName) => _pick(
    en: '$categoryName Budget',
    ckb: 'بودجەی $categoryName',
    ar: 'ميزانية $categoryName',
  );
  String get budgetLimitLabel =>
      _pick(en: 'Budget limit', ckb: 'سنووری بودجە', ar: 'حد الميزانية');
  String budgetSpentOfLimit(String spent, String limit) => _pick(
    en: '$spent of $limit',
    ckb: '$spent لە $limit',
    ar: '$spent من $limit',
  );
  String budgetSpentNoBudget(String spent) => _pick(
    en: '$spent spent • No budget',
    ckb: '$spent خەرجکراوە • بودجە نییە',
    ar: '$spent مصروف • لا توجد ميزانية',
  );
  String budgetLeft(String remaining) => _pick(
    en: '$remaining left',
    ckb: '$remaining ماوە',
    ar: 'متبقي $remaining',
  );
  String budgetOver(String over) => _pick(
    en: '$over over',
    ckb: '$over لە سنوور زیاترە',
    ar: 'تجاوز بمقدار $over',
  );
  String get removeBudgetTooltip =>
      _pick(en: 'Remove budget', ckb: 'سڕینەوەی بودجە', ar: 'إزالة الميزانية');
  String get editBudgetTooltip => _pick(
    en: 'Edit budget',
    ckb: 'دەستکاریکردنی بودجە',
    ar: 'تعديل الميزانية',
  );
  String get setBudgetTooltip =>
      _pick(en: 'Set budget', ckb: 'دانانی بودجە', ar: 'تعيين الميزانية');

  // Categories manager
  String get categoriesTitle =>
      _pick(en: 'Categories', ckb: 'هاوپۆلەکان', ar: 'الفئات');
  String get addCategoryTooltip =>
      _pick(en: 'Add category', ckb: 'زیادکردنی هاوپۆل', ar: 'إضافة فئة');
  String get defaultCategoryLabel =>
      _pick(en: 'Default category', ckb: 'هاوپۆلی بنەڕەتی', ar: 'فئة افتراضية');
  String get customCategoryLabel =>
      _pick(en: 'Custom', ckb: 'تایبەت', ar: 'مخصصة');
  String get categoryInUseError => _pick(
    en: 'Cannot delete category because it is used by existing expenses.',
    ckb: 'ئەم هاوپۆلە ناتوانرێت بسڕدرێتەوە چونکە لە خەرجییەکاندا بەکارهاتووە.',
    ar: 'لا يمكن حذف الفئة لأنها مستخدمة في مصروفات حالية.',
  );
  String get editCategoryTooltip => _pick(
    en: 'Edit category',
    ckb: 'دەستکاریکردنی هاوپۆل',
    ar: 'تعديل الفئة',
  );
  String get deleteCategoryTooltip =>
      _pick(en: 'Delete category', ckb: 'سڕینەوەی هاوپۆل', ar: 'حذف الفئة');
  String get newCategory =>
      _pick(en: 'New Category', ckb: 'هاوپۆلی نوێ', ar: 'فئة جديدة');
  String get editCategory => _pick(
    en: 'Edit Category',
    ckb: 'دەستکاریکردنی هاوپۆل',
    ar: 'تعديل الفئة',
  );
  String get categoryNameLabel =>
      _pick(en: 'Category name', ckb: 'ناوی هاوپۆل', ar: 'اسم الفئة');
  String get iconLabel => _pick(en: 'Icon', ckb: 'ئایکۆن', ar: 'الأيقونة');
  String get colorLabel => _pick(en: 'Color', ckb: 'ڕەنگ', ar: 'اللون');

  // Settings screen
  String get settingsTitle =>
      _pick(en: 'Settings', ckb: 'ڕێکخستنەکان', ar: 'الإعدادات');
  String get languageLabel => _pick(en: 'Language', ckb: 'زمان', ar: 'اللغة');
  String get currencySymbolLabel =>
      _pick(en: 'Currency Symbol', ckb: 'هێمای دراو', ar: 'رمز العملة');
  String get appearanceLabel =>
      _pick(en: 'Appearance', ckb: 'ڕووکار', ar: 'المظهر');
  String get themeSystem => _pick(en: 'System', ckb: 'سیستەم', ar: 'النظام');
  String get themeLight => _pick(en: 'Light', ckb: 'ڕووناک', ar: 'فاتح');
  String get themeDark => _pick(en: 'Dark', ckb: 'تاریک', ar: 'داكن');
  String get manageCategories => _pick(
    en: 'Manage Categories',
    ckb: 'بەڕێوەبردنی هاوپۆلەکان',
    ar: 'إدارة الفئات',
  );
  String get manageCategoriesSubtitle => _pick(
    en: 'Add, edit, or remove custom categories',
    ckb: 'زیادکردن، دەستکاری یان سڕینەوەی هاوپۆلە دروستکراوەکان',
    ar: 'إضافة أو تعديل أو إزالة الفئات المخصصة',
  );
  String get exportCsvTitle => _pick(
    en: 'Save or Share PDF',
    ckb: 'پاشەکەوت یان هاوبەشکردنی PDF',
    ar: 'حفظ أو مشاركة PDF',
  );
  String get exportCsvSubtitle => _pick(
    en: 'Choose expenses and sort order to save or share as PDF',
    ckb:
        'خەرجییەکان و جۆری ڕیزکردن هەڵبژێرە بۆ پاشەکەوت یان هاوبەشکردن وەک PDF',
    ar: 'اختر المصروفات وطريقة الترتيب للحفظ أو المشاركة بصيغة PDF',
  );
  String get pdfOptionsTitle => _pick(
    en: 'Export PDF Report',
    ckb: 'هەناردەکردنی ڕاپۆرتی PDF',
    ar: 'تصدير تقرير PDF',
  );
  String get dateRangeScopeLabel =>
      _pick(en: 'Date Range', ckb: 'ماوەی بەروار', ar: 'نطاق التاريخ');
  String get scopeAllExpenses =>
      _pick(en: 'All expenses', ckb: 'هەموو خەرجییەکان', ar: 'جميع المصروفات');
  String get scopeThisMonth =>
      _pick(en: 'This month', ckb: 'ئەم مانگە', ar: 'هذا الشهر');
  String get scopeCustomRange =>
      _pick(en: 'Custom range', ckb: 'ماوەی دیاریکراو', ar: 'نطاق مخصص');
  String get selectDateRangeButton => _pick(
    en: 'Select date range',
    ckb: 'ماوەی بەروار هەڵبژێرە',
    ar: 'اختر نطاق التاريخ',
  );
  String get sharePdfAction =>
      _pick(en: 'Share PDF', ckb: 'هاوبەشکردنی PDF', ar: 'مشاركة PDF');
  String get saveToDeviceAction => _pick(
    en: 'Save to Storage',
    ckb: 'پاشەکەوتکردن لە ئامێر',
    ar: 'حفظ في الجهاز',
  );
  String savedPdfSuccess(String location) => _pick(
    en: 'Saved PDF to: $location',
    ckb: 'فایلی PDF پاشەکەوت کرا لە: $location',
    ar: 'تم حفظ PDF في: $location',
  );
  String get expenseReportTitle => _pick(
    en: 'SpendWise Expense Report',
    ckb: 'ڕاپۆرتی خەرجییەکانی SpendWise',
    ar: 'تقرير مصروفات SpendWise',
  );
  String get generatedOnLabel =>
      _pick(en: 'Generated', ckb: 'دروستکراوە لە', ar: 'تاريخ الإنشاء');
  String selectedSummaryLine(int count, String totalFormatted) => _pick(
    en: '$count selected • $totalFormatted',
    ckb: '$count هەڵبژێردراو • $totalFormatted',
    ar: '$count محدد • $totalFormatted',
  );
  String get noExpensesToExport => _pick(
    en: 'No expenses to export.',
    ckb: 'هیچ خەرجییەک نییە بۆ هەناردەکردن.',
    ar: 'لا توجد مصروفات للتصدير.',
  );
  String exportFailed(Object error) => _pick(
    en: 'Export failed: $error',
    ckb: 'هەناردەکردن سەرکەوتوو نەبوو: $error',
    ar: 'فشل التصدير: $error',
  );
  String get seedDebugTitle => _pick(
    en: 'Seed 5,000 Debug Expenses',
    ckb: 'زیادکردنی 5,000 خەرجیی تاقیکاری',
    ar: 'إضافة 5,000 مصروف تجريبي',
  );
  String get debugModeOnly => _pick(
    en: 'Debug mode only',
    ckb: 'تەنها لە دۆخی دیباگدا',
    ar: 'لوضع التصحيح فقط',
  );
  String seededCountMsg(int count) => _pick(
    en: 'Seeded $count debug expenses',
    ckb: '$count خەرجیی تاقیکاری زیادکران',
    ar: 'تمت إضافة $count مصروف تجريبي',
  );
  String get removeSeededTitle => _pick(
    en: 'Remove Seeded Debug Expenses',
    ckb: 'سڕینەوەی خەرجییە تاقیکارییەکان',
    ar: 'إزالة المصروفات التجريبية',
  );
  String get removeSeededSubtitle => _pick(
    en: 'Delete debug-seeded entries while keeping real expenses',
    ckb: 'سڕینەوەی خەرجییە تاقیکارییەکان لەگەڵ پاراستنی خەرجییە ڕاستەقینەکان',
    ar: 'حذف الإدخالات التجريبية مع الإبقاء على المصروفات الحقيقية',
  );
  String get noSeededFound => _pick(
    en: 'No seeded debug expenses found',
    ckb: 'هیچ خەرجییەکی تاقیکاری نەدۆزرایەوە',
    ar: 'لم يتم العثور على مصروفات تجريبية',
  );
  String removedSeededCountMsg(int count) => _pick(
    en: 'Removed $count seeded debug expenses',
    ckb: '$count خەرجیی تاقیکاری سڕانەوە',
    ar: 'تمت إزالة $count مصروف تجريبي',
  );
  String get clearAllDataTitle => _pick(
    en: 'Clear All Data',
    ckb: 'سڕینەوەی هەموو داتاکان',
    ar: 'مسح جميع البيانات',
  );
  String get clearAllDataSubtitle => _pick(
    en: 'Remove all expenses, budgets, and custom categories',
    ckb: 'سڕینەوەی هەموو خەرجییەکان، بودجەکان و هاوپۆلە تایبەتەکان',
    ar: 'حذف جميع المصروفات والميزانيات والفئات المخصصة',
  );
  String get clearAllDataConfirmTitle => _pick(
    en: 'Clear all data?',
    ckb: 'هەموو داتاکان بسڕدرێنەوە؟',
    ar: 'هل تريد مسح جميع البيانات؟',
  );
  String get clearAllDataConfirmBody => _pick(
    en: 'This will permanently delete all expenses, budgets, and custom categories from the local database.',
    ckb: 'ئەمە هەموو خەرجییەکان، بودجەکان و هاوپۆلە تایبەتەکان بە تەواوی لە بنکەدراوە دەسڕێتەوە.',
    ar: 'سيؤدي هذا إلى حذف جميع المصروفات والميزانيات والفئات المخصصة نهائياً من قاعدة البيانات المحلية.',
  );
  String get clearAllDataAction =>
      _pick(en: 'Clear Data', ckb: 'سڕینەوەی داتا', ar: 'مسح البيانات');
  String get allDataClearedMsg => _pick(
    en: 'All database data cleared',
    ckb: 'هەموو داتای بنکەدراوە سڕایەوە',
    ar: 'تم مسح جميع بيانات قاعدة البيانات',
  );
  String get convertCurrencyTitle => _pick(
    en: 'Convert Existing Amounts?',
    ckb: 'بڕە تۆمارکراوەکان بگۆڕدرێن؟',
    ar: 'تحويل المبالغ الحالية؟',
  );
  String convertCurrencyBody(String fromCode, String toCode) => _pick(
    en: 'Convert existing expenses and budgets from $fromCode to $toCode, or change only the symbol.',
    ckb:
        'خەرجی و بودجە تۆمارکراوەکان لە $fromCode بۆ $toCode بگۆڕە، یان تەنها هێماکە بگۆڕە.',
    ar: 'قم بتحويل المصروفات والميزانيات الحالية من $fromCode إلى $toCode، أو غيّر الرمز فقط.',
  );
  String get fetchingRateLabel => _pick(
    en: 'Fetching today\'s exchange rate...',
    ckb: 'وەرگرتنی نرخی ئەمڕۆ...',
    ar: 'جارٍ جلب سعر الصرف لليوم...',
  );
  String rateSourceLiveMarket(String? date) => _pick(
    en: date == null ? 'Live market rate' : 'Live market rate ($date)',
    ckb: date == null ? 'نرخی ڕاستەوخۆی بازاڕ' : 'نرخی ڕاستەوخۆی بازاڕ ($date)',
    ar: date == null ? 'سعر السوق المباشر' : 'سعر السوق المباشر ($date)',
  );
  String get rateSourceGemini => _pick(
    en: 'Rate source: Gemini AI + Search',
    ckb: 'سەرچاوەی نرخ: Gemini AI + گەڕان',
    ar: 'مصدر السعر: Gemini AI + بحث',
  );
  String get rateSourceFallback => _pick(
    en: 'Rate source: Offline reference',
    ckb: 'سەرچاوەی نرخ: نرخی بنەڕەتی ئۆفلاین',
    ar: 'مصدر السعر: السعر المرجعي دون اتصال',
  );
  String get refreshRateTooltip =>
      _pick(en: 'Refresh rate', ckb: 'نوێکردنەوەی نرخ', ar: 'تحديث السعر');
  String get exchangeRateLabel =>
      _pick(en: 'Exchange rate', ckb: 'نرخی ئاڵوگۆڕ', ar: 'سعر الصرف');
  String get symbolOnlyAction =>
      _pick(en: 'Symbol Only', ckb: 'تەنها هێما', ar: 'الرمز فقط');
  String get convertAndSwitchAction => _pick(
    en: 'Convert & Switch',
    ckb: 'گۆڕین و جێبەجێکردن',
    ar: 'تحويل وتبديل',
  );
  String convertedCurrencyMsg(String targetCode) => _pick(
    en: 'Converted all amounts to $targetCode',
    ckb: 'هەموو بڕەکان گۆڕدران بۆ $targetCode',
    ar: 'تم تحويل جميع المبالغ إلى $targetCode',
  );

  // Translation across languages
  String get translateDataTitle => _pick(
    en: 'Translate Expenses & Categories',
    ckb: 'وەرگێڕانی خەرجی و هاوپۆلەکان',
    ar: 'ترجمة المصروفات والفئات',
  );
  String get translateDataSubtitle => _pick(
    en: 'Translate expense titles, notes, and custom categories via API',
    ckb: 'ناونیشان و تێبینی خەرجییەکان و هاوپۆلە تایبەتەکان وەربگێڕە',
    ar: 'ترجمة عناوين المصروفات وملاحظاتها والفئات المخصصة عبر الخدمة',
  );
  String get translateLanguageDialogTitle => _pick(
    en: 'Translate Everything?',
    ckb: 'هەموو شتێک وەربگێڕدرێت؟',
    ar: 'هل تريد ترجمة كل شيء؟',
  );
  String translateLanguageDialogBody(String targetLangName) => _pick(
    en: 'Translate existing expense titles, notes, and custom categories into $targetLangName, or change interface text only.',
    ckb:
        'ناونیشان و تێبینی خەرجییەکان و هاوپۆلە تایبەتەکان وەربگێڕە بۆ $targetLangName، یان تەنها زمانی ڕووکار بگۆڕە.',
    ar: 'قم بترجمة عناوين المصروفات وملاحظاتها والفئات المخصصة إلى $targetLangName، أو غيّر لغة الواجهة فقط.',
  );
  String get interfaceOnlyAction =>
      _pick(en: 'Interface Only', ckb: 'تەنها ڕووکار', ar: 'الواجهة فقط');
  String get translateAllAction => _pick(
    en: 'Translate Everything',
    ckb: 'وەرگێڕانی هەموو',
    ar: 'ترجمة الكل',
  );
  String translatingProgress(int done, int total) => _pick(
    en: 'Translating ($done / $total)...',
    ckb: 'وەرگێڕان ($done / $total)...',
    ar: 'جارٍ الترجمة ($done / $total)...',
  );
  String translatedSummaryMsg(int count, String targetLangName) => _pick(
    en: 'Translated $count items to $targetLangName',
    ckb: '$count بڕگە وەرگێڕدران بۆ $targetLangName',
    ar: 'تمت ترجمة $count عناصر إلى $targetLangName',
  );
  String get nothingToTranslateMsg => _pick(
    en: 'Everything is already in this language or nothing to translate.',
    ckb: 'هەموو داتاکان پێشتر بەم زمانەن یان هیچ شتێک نییە بۆ وەرگێڕان.',
    ar: 'كل البيانات بهذه اللغة بالفعل أو لا توجد نصوص للترجمة.',
  );
  String get translationPartialError => _pick(
    en: 'Could not translate some entries; unchanged items were kept.',
    ckb: 'هەندێک بڕگە وەرنەگێڕدران؛ وەک خۆیان پارێزران.',
    ar: 'تعذر ترجمة بعض العناصر؛ تم الإبقاء عليها كما هي.',
  );
  String translationSourceLabel(String source) => switch (source) {
    'gemini' => _pick(
      en: 'Source: Gemini AI',
      ckb: 'سەرچاوە: Gemini AI',
      ar: 'المصدر: Gemini AI',
    ),
    _ => _pick(
      en: 'Source: Translation API',
      ckb: 'سەرچاوە: خزمەتگوزاری وەرگێڕان',
      ar: 'المصدر: خدمة الترجمة',
    ),
  };
  String languageDisplayName(String code) => switch (code) {
    'ckb' => _pick(
      en: 'Kurdish (Sorani)',
      ckb: 'کوردی (سۆرانی)',
      ar: 'الكردية (السورانية)',
    ),
    'ar' => _pick(en: 'Arabic', ckb: 'عەرەبی', ar: 'العربية'),
    _ => _pick(en: 'English', ckb: 'ئینگلیزی', ar: 'الإنجليزية'),
  };

  // Default seeded categories
  String localizeCategoryName(String rawName, {bool isDefault = true}) {
    if (!isDefault) return rawName;
    return switch (rawName) {
      'Food' => _pick(en: 'Food', ckb: 'خواردن', ar: 'الطعام'),
      'Transport' => _pick(en: 'Transport', ckb: 'هاتوچۆ', ar: 'المواصلات'),
      'Bills' => _pick(en: 'Bills', ckb: 'پسوڵەکان', ar: 'الفواتير'),
      'Shopping' => _pick(en: 'Shopping', ckb: 'بازاڕکردن', ar: 'التسوق'),
      'Entertainment' => _pick(
        en: 'Entertainment',
        ckb: 'کات بەسەربردن',
        ar: 'الترفيه',
      ),
      'Health' => _pick(en: 'Health', ckb: 'تەندروستی', ar: 'الصحة'),
      'Education' => _pick(en: 'Education', ckb: 'پەروەردە', ar: 'التعليم'),
      'Other' => _pick(en: 'Other', ckb: 'هیتر', ar: 'أخرى'),
      _ => rawName,
    };
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'ckb', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture<AppLocalizations>(AppLocalizations(locale));

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}

extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
