import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/debug_expense_seeder.dart';
import '../../../../core/database/spendwise_database.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../budgets/presentation/providers/budget_provider.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../../expenses/presentation/providers/expense_provider.dart';
import '../../data/services/currency_conversion_service.dart';
import '../providers/settings_provider.dart';
import '../widgets/currency_conversion_dialog.dart';
import '../widgets/pdf_export_options_dialog.dart';
import '../widgets/translate_data_dialog.dart';

/// Settings screen for currency, theme, category manager, and CSV export.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isExporting = false;
  bool _isSeeding = false;
  bool _isClearingSeeded = false;
  bool _isClearingAll = false;

  Future<void> _refreshAfterDataChange() async {
    final categoryProvider = context.read<CategoryProvider>();
    final expenseProvider = context.read<ExpenseProvider>();
    final budgetProvider = context.read<BudgetProvider>();
    final settingsProvider = context.read<SettingsProvider>();
    await categoryProvider.loadCategories();
    await expenseProvider.loadMonthData();
    await budgetProvider.loadBudgets(expenseProvider.selectedMonthKey);
    await settingsProvider.loadSettings();
  }

  Future<void> _seedDebugData() async {
    final seeder = context.read<DebugExpenseSeeder?>();
    if (seeder == null) return;
    final l10n = context.l10n;
    setState(() => _isSeeding = true);
    final count = await seeder.seedExpenses();
    if (!mounted) return;
    await _refreshAfterDataChange();
    if (!mounted) return;
    setState(() => _isSeeding = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.seededCountMsg(count))));
  }

  Future<void> _clearSeededDebugData() async {
    final seeder = context.read<DebugExpenseSeeder?>();
    if (seeder == null) return;
    final l10n = context.l10n;
    setState(() => _isClearingSeeded = true);
    final removed = await seeder.clearSeededExpenses();
    if (!mounted) return;
    await _refreshAfterDataChange();
    if (!mounted) return;
    setState(() => _isClearingSeeded = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          removed == 0
              ? l10n.noSeededFound
              : l10n.removedSeededCountMsg(removed),
        ),
      ),
    );
  }

  Future<void> _clearAllDatabaseData() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.clearAllDataConfirmTitle),
        content: Text(l10n.clearAllDataConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.clearAllDataAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final database = context.read<SpendWiseDatabase>();
    setState(() => _isClearingAll = true);
    await database.clearAllData();
    if (!mounted) return;
    await _refreshAfterDataChange();
    if (!mounted) return;
    setState(() => _isClearingAll = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.allDataClearedMsg)));
  }

  Future<void> _exportPdf() async {
    final expenseProvider = context.read<ExpenseProvider>();
    final categoryProvider = context.read<CategoryProvider>();
    final currency = context.read<SettingsProvider>().currencySymbol;

    final expenses = await expenseProvider.fetchAllExpenses();
    if (!mounted) return;

    await PdfExportOptionsDialog.showAndExport(
      context: context,
      allExpenses: expenses,
      categories: categoryProvider.categories,
      currencySymbol: currency,
      onLoadingChanged: (loading) => setState(() => _isExporting = loading),
    );
  }

  Future<void> _onSelectCurrency(String targetSymbol) async {
    final settings = context.read<SettingsProvider>();
    if (targetSymbol == settings.currencySymbol) return;

    final database = context.read<SpendWiseDatabase>();
    final hasData = await database.hasAnyFinancialData();
    if (!mounted) return;

    if (!hasData) {
      await settings.setCurrencySymbol(targetSymbol);
      return;
    }

    final decision = await showDialog<CurrencySwitchDecision>(
      context: context,
      builder: (_) => CurrencyConversionDialog(
        fromSymbol: settings.currencySymbol,
        toSymbol: targetSymbol,
        apiKey: settings.geminiApiKey,
      ),
    );
    if (decision == null || !mounted) return;

    if (!decision.convert) {
      await settings.setCurrencySymbol(targetSymbol);
      return;
    }

    final rate = decision.rate;
    if (rate == null || rate <= 0) return;

    final l10n = context.l10n;
    await database.convertAllAmounts(
      rate: rate,
      targetCurrencySymbol: targetSymbol,
    );
    if (!mounted) return;
    await _refreshAfterDataChange();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.convertedCurrencyMsg(
            CurrencyConversionService.codeForSymbol(targetSymbol),
          ),
        ),
      ),
    );
  }

  Future<void> _onSelectLanguage(String targetLanguageCode) async {
    final settings = context.read<SettingsProvider>();
    final previousLanguageCode = settings.languageCode;
    if (targetLanguageCode == previousLanguageCode) return;

    final database = context.read<SpendWiseDatabase>();
    await settings.setLanguageCode(targetLanguageCode);
    if (!mounted) return;

    final hasData = await database.hasAnyTranslatableText();
    if (!mounted || !hasData) return;

    final outcome = await showDialog<TranslateSwitchOutcome>(
      context: context,
      barrierDismissible: false,
      builder: (_) => TranslateDataDialog(
        database: database,
        targetLanguageCode: targetLanguageCode,
        sourceLanguageHint: previousLanguageCode,
        apiKey: settings.geminiApiKey,
        askBeforeTranslating: true,
      ),
    );
    if (!mounted) return;

    if (outcome == null || outcome == TranslateSwitchOutcome.cancelled) {
      await settings.setLanguageCode(previousLanguageCode);
    } else if (outcome == TranslateSwitchOutcome.translated) {
      await _refreshAfterDataChange();
    }
  }

  Future<void> _translateExistingDataNow() async {
    final settings = context.read<SettingsProvider>();
    final database = context.read<SpendWiseDatabase>();
    final outcome = await showDialog<TranslateSwitchOutcome>(
      context: context,
      barrierDismissible: false,
      builder: (_) => TranslateDataDialog(
        database: database,
        targetLanguageCode: settings.languageCode,
        sourceLanguageHint: settings.languageCode,
        apiKey: settings.geminiApiKey,
        askBeforeTranslating: false,
      ),
    );
    if (!mounted || outcome != TranslateSwitchOutcome.translated) return;
    await _refreshAfterDataChange();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.languageLabel,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('English'),
                        selected: settings.languageCode == 'en',
                        onSelected: (_) => _onSelectLanguage('en'),
                      ),
                      ChoiceChip(
                        label: const Text('کوردی (سۆرانی)'),
                        selected: settings.languageCode == 'ckb',
                        onSelected: (_) => _onSelectLanguage('ckb'),
                      ),
                      ChoiceChip(
                        label: const Text('العربية'),
                        selected: settings.languageCode == 'ar',
                        onSelected: (_) => _onSelectLanguage('ar'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.currencySymbolLabel,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final symbol in AppConstants.supportedCurrencies)
                        ChoiceChip(
                          label: Text(symbol.trim()),
                          selected: settings.currencySymbol == symbol,
                          onSelected: (_) => _onSelectCurrency(symbol),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.appearanceLabel,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'system',
                        label: Text(l10n.themeSystem),
                      ),
                      ButtonSegment(
                        value: 'light',
                        label: Text(l10n.themeLight),
                      ),
                      ButtonSegment(value: 'dark', label: Text(l10n.themeDark)),
                    ],
                    selected: {settings.themeModeString},
                    onSelectionChanged: (selection) {
                      settings.setThemeMode(selection.first);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: Text(l10n.manageCategories),
                  subtitle: Text(l10n.manageCategoriesSubtitle),
                  trailing: Icon(
                    l10n.isRtl ? Icons.chevron_left : Icons.chevron_right,
                  ),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.categories),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.translate_rounded),
                  title: Text(l10n.translateDataTitle),
                  subtitle: Text(l10n.translateDataSubtitle),
                  trailing: Icon(
                    l10n.isRtl ? Icons.chevron_left : Icons.chevron_right,
                  ),
                  onTap: _translateExistingDataNow,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: Text(l10n.exportCsvTitle),
                  subtitle: Text(l10n.exportCsvSubtitle),
                  trailing: _isExporting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share_outlined),
                  onTap: _isExporting ? null : _exportPdf,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.delete_forever_outlined,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(l10n.clearAllDataTitle),
                  subtitle: Text(l10n.clearAllDataSubtitle),
                  trailing: _isClearingAll
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.delete_outline),
                  onTap: _isClearingAll ? null : _clearAllDatabaseData,
                ),
                if (kDebugMode) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.bug_report_outlined),
                    title: Text(l10n.seedDebugTitle),
                    subtitle: Text(l10n.debugModeOnly),
                    trailing: _isSeeding
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.play_arrow_outlined),
                    onTap: (_isSeeding || _isClearingSeeded)
                        ? null
                        : _seedDebugData,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.cleaning_services_outlined,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    title: Text(l10n.removeSeededTitle),
                    subtitle: Text(l10n.removeSeededSubtitle),
                    trailing: _isClearingSeeded
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.delete_sweep_outlined),
                    onTap: (_isSeeding || _isClearingSeeded)
                        ? null
                        : _clearSeededDebugData,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
