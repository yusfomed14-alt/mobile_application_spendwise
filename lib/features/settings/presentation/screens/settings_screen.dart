import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/debug_expense_seeder.dart';
import '../../../../core/router/app_router.dart';
import '../../../budgets/presentation/providers/budget_provider.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../../expenses/presentation/providers/expense_provider.dart';
import '../../data/services/csv_export_service.dart';
import '../providers/settings_provider.dart';

/// Settings screen for currency, theme, category manager, and CSV export.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isExporting = false;
  bool _isSeeding = false;

  Future<void> _seedDebugData() async {
    final seeder = context.read<DebugExpenseSeeder?>();
    if (seeder == null) return;
    setState(() => _isSeeding = true);
    final count = await seeder.seedExpenses();
    if (!mounted) return;
    final expenseProvider = context.read<ExpenseProvider>();
    final budgetProvider = context.read<BudgetProvider>();
    await expenseProvider.loadMonthData();
    await budgetProvider.loadBudgets(expenseProvider.selectedMonthKey);
    if (!mounted) return;
    setState(() => _isSeeding = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Seeded $count debug expenses')));
  }

  Future<void> _exportCsv() async {
    setState(() => _isExporting = true);
    final expenseProvider = context.read<ExpenseProvider>();
    final categoryProvider = context.read<CategoryProvider>();

    final expenses = await expenseProvider.fetchAllExpenses();
    if (!mounted) return;

    if (expenses.isEmpty) {
      setState(() => _isExporting = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No expenses to export.')));
      return;
    }

    final categoriesById = {
      for (final c in categoryProvider.categories)
        if (c.id != null) c.id!: c,
    };

    final box = context.findRenderObject() as RenderBox?;
    final shareOrigin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;

    try {
      await const CsvExportService().exportAndShare(
        expenses: expenses,
        categoriesById: categoriesById,
        sharePositionOrigin: shareOrigin,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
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
                    'Currency Symbol',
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
                          onSelected: (_) => settings.setCurrencySymbol(symbol),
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
                    'Appearance',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'system', label: Text('System')),
                      ButtonSegment(value: 'light', label: Text('Light')),
                      ButtonSegment(value: 'dark', label: Text('Dark')),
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
                  title: const Text('Manage Categories'),
                  subtitle: const Text(
                    'Add, edit, or remove custom categories',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.categories),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: const Text('Export Expenses (CSV)'),
                  subtitle: const Text('Share all expenses as a CSV file'),
                  trailing: _isExporting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share_outlined),
                  onTap: _isExporting ? null : _exportCsv,
                ),
                if (kDebugMode) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.bug_report_outlined),
                    title: const Text('Seed 5,000 Debug Expenses'),
                    subtitle: const Text('Debug mode only'),
                    trailing: _isSeeding
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.play_arrow_outlined),
                    onTap: _isSeeding ? null : _seedDebugData,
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
