import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../utils/date_utils.dart';

/// Provides RTL [WidgetsLocalizations] for Central Kurdish (Sorani, `ckb`).
class CkbWidgetsLocalizationsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const CkbWidgetsLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ckb';

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(const _CkbWidgetsLocalizations());

  @override
  bool shouldReload(
    covariant LocalizationsDelegate<WidgetsLocalizations> old,
  ) => false;
}

class _CkbWidgetsLocalizations extends DefaultWidgetsLocalizations {
  const _CkbWidgetsLocalizations();

  @override
  TextDirection get textDirection => TextDirection.rtl;
}

/// Kurdish Sorani (`ckb`) [MaterialLocalizations] backed by RTL Material
/// behavior with Kurdish Sorani buttons, tooltips, and calendar strings.
class CkbMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const CkbMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ckb';

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    // Ensure Arabic/RTL Material defaults and intl symbols are initialized.
    GlobalMaterialLocalizations.delegate.load(const Locale('ar'));
    return SynchronousFuture<MaterialLocalizations>(
      _CkbMaterialLocalizations(
        fullYearFormat: intl.DateFormat.y('en'),
        compactDateFormat: intl.DateFormat.yMd('en'),
        shortDateFormat: intl.DateFormat.yMMMd('en'),
        mediumDateFormat: intl.DateFormat.MMMEd('en'),
        longDateFormat: intl.DateFormat.yMMMMEEEEd('en'),
        yearMonthFormat: intl.DateFormat.yMMMM('en'),
        shortMonthDayFormat: intl.DateFormat.MMMd('en'),
        decimalFormat: intl.NumberFormat.decimalPattern('en'),
        twoDigitZeroPaddedFormat: intl.NumberFormat('00', 'en'),
      ),
    );
  }

  @override
  bool shouldReload(
    covariant LocalizationsDelegate<MaterialLocalizations> old,
  ) => false;
}

class _CkbMaterialLocalizations extends MaterialLocalizationAr {
  const _CkbMaterialLocalizations({
    required super.fullYearFormat,
    required super.compactDateFormat,
    required super.shortDateFormat,
    required super.mediumDateFormat,
    required super.longDateFormat,
    required super.yearMonthFormat,
    required super.shortMonthDayFormat,
    required super.decimalFormat,
    required super.twoDigitZeroPaddedFormat,
  }) : super(localeName: 'ckb');

  @override
  String get okButtonLabel => 'باشە';

  @override
  String get cancelButtonLabel => 'هەڵوەشاندنەوە';

  @override
  String get closeButtonLabel => 'داخستن';

  @override
  String get closeButtonTooltip => 'داخستن';

  @override
  String get backButtonTooltip => 'گەڕانەوە';

  @override
  String get moreButtonTooltip => 'زیاتر';

  @override
  String get deleteButtonTooltip => 'سڕینەوە';

  @override
  String get saveButtonLabel => 'خەزنکردن';

  @override
  String get continueButtonLabel => 'بەردەوامبوون';

  @override
  String get nextPageTooltip => 'پەڕەی داهاتوو';

  @override
  String get previousPageTooltip => 'پەڕەی پێشوو';

  @override
  String get nextMonthTooltip => 'مانگی داهاتوو';

  @override
  String get previousMonthTooltip => 'مانگی پێشوو';

  @override
  String get datePickerHelpText => 'بەروار هەڵبژێرە';

  @override
  String get dateRangePickerHelpText => 'ماوەی بەروار هەڵبژێرە';

  @override
  String get dateInputLabel => 'بەروار بنووسە';

  @override
  String get dateRangeStartLabel => 'بەرواری دەستپێک';

  @override
  String get dateRangeEndLabel => 'بەرواری کۆتایی';

  @override
  String get invalidDateFormatLabel => 'شێوازێکی نادروست.';

  @override
  String get invalidDateRangeLabel => 'ماوەیەکی نادروست.';

  @override
  String get dateOutOfRangeLabel => 'لە دەرەوەی مەودای ڕێگەپێدراوە.';

  @override
  String get calendarModeButtonLabel => 'گۆڕین بۆ ڕۆژژمێر';

  @override
  String get inputDateModeButtonLabel => 'گۆڕین بۆ نووسین';

  @override
  String get selectYearSemanticsLabel => 'ساڵ هەڵبژێرە';

  @override
  String get clearButtonTooltip => 'پاککردنەوەی دەق';

  @override
  String get modalBarrierDismissLabel => 'داخستن';

  @override
  String get drawerLabel => 'پێڕستی ڕێنیشاندەر';

  @override
  String get dialogLabel => 'پەنجەرە';

  @override
  String get alertDialogLabel => 'ئاگاداری';

  @override
  List<String> get narrowWeekdays => const ['ی', 'د', 'س', 'چ', 'پ', 'هـ', 'ش'];

  @override
  int get firstDayOfWeekIndex => 6; // Saturday (common in Iraq / Kurdistan)

  @override
  String formatMonthYear(DateTime date) => AppDateUtils.formatMonthYear(
    AppDateUtils.monthKey(date),
    languageCode: 'ckb',
  );

  @override
  String formatMediumDate(DateTime date) =>
      AppDateUtils.formatFullDate(date, languageCode: 'ckb');

  @override
  String formatFullDate(DateTime date) =>
      AppDateUtils.formatFullDate(date, languageCode: 'ckb');
}

/// Fallback [CupertinoLocalizations] for `ckb` using Arabic RTL localization.
class CkbCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const CkbCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ckb';

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.load(const Locale('ar'));

  @override
  bool shouldReload(
    covariant LocalizationsDelegate<CupertinoLocalizations> old,
  ) => false;
}
