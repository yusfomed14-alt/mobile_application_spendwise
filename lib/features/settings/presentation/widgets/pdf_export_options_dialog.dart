import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../expenses/domain/entities/expense.dart';
import '../../../expenses/domain/entities/expense_filter.dart';
import '../../data/services/pdf_export_service.dart';

enum ExportDateScope { all, thisMonth, custom }

/// Result returned when the user confirms PDF export or share options.
class PdfExportSelection {
  const PdfExportSelection({
    required this.expenses,
    required this.sortType,
    required this.scopeDescription,
    required this.categoryDescription,
    this.action = PdfExportAction.share,
  });

  final List<Expense> expenses;
  final ExpenseSortType sortType;
  final String scopeDescription;
  final String categoryDescription;
  final PdfExportAction action;
}

/// Dialog allowing the user to pick what expenses to share as PDF and how to sort them.
class PdfExportOptionsDialog extends StatefulWidget {
  const PdfExportOptionsDialog({
    super.key,
    required this.allExpenses,
    required this.categories,
    required this.currencySymbol,
    this.initialCategoryId,
    this.initialDateRange,
    this.initialSortType = ExpenseSortType.dateDesc,
  });

  final List<Expense> allExpenses;
  final List<Category> categories;
  final String currencySymbol;
  final int? initialCategoryId;
  final DateTimeRange? initialDateRange;
  final ExpenseSortType initialSortType;

  /// Opens the PDF options dialog and shares the selected expenses if confirmed.
  static Future<void> showAndExport({
    required BuildContext context,
    required List<Expense> allExpenses,
    required List<Category> categories,
    required String currencySymbol,
    required ValueChanged<bool> onLoadingChanged,
    int? initialCategoryId,
    DateTimeRange? initialDateRange,
    ExpenseSortType initialSortType = ExpenseSortType.dateDesc,
  }) async {
    final l10n = context.l10n;
    if (allExpenses.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.noExpensesToExport)));
      return;
    }

    final selection = await showDialog<PdfExportSelection>(
      context: context,
      builder: (_) => PdfExportOptionsDialog(
        allExpenses: allExpenses,
        categories: categories,
        currencySymbol: currencySymbol,
        initialCategoryId: initialCategoryId,
        initialDateRange: initialDateRange,
        initialSortType: initialSortType,
      ),
    );
    if (selection == null || !context.mounted) return;

    final box = context.findRenderObject() as RenderBox?;
    final shareOrigin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;

    onLoadingChanged(true);
    try {
      final savedLocation = await const PdfExportService().exportPdf(
        expenses: selection.expenses,
        categoriesById: {
          for (final c in categories)
            if (c.id != null) c.id!: c,
        },
        currencySymbol: currencySymbol,
        sortType: selection.sortType,
        l10n: l10n,
        action: selection.action,
        scopeDescription: selection.scopeDescription,
        categoryDescription: selection.categoryDescription,
        sharePositionOrigin: shareOrigin,
      );
      if (selection.action == PdfExportAction.saveToDevice && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.savedPdfSuccess(savedLocation))),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.exportFailed(e))));
      }
    } finally {
      if (context.mounted) {
        onLoadingChanged(false);
      }
    }
  }

  @override
  State<PdfExportOptionsDialog> createState() => _PdfExportOptionsDialogState();
}

class _PdfExportOptionsDialogState extends State<PdfExportOptionsDialog> {
  late ExportDateScope _scope;
  DateTimeRange? _customRange;
  int? _selectedCategoryId;
  late ExpenseSortType _sortType;

  @override
  void initState() {
    super.initState();
    _customRange = widget.initialDateRange;
    _scope = widget.initialDateRange != null
        ? ExportDateScope.custom
        : ExportDateScope.all;
    _selectedCategoryId = widget.initialCategoryId;
    _sortType = widget.initialSortType;
  }

  List<Expense> _filteredExpenses() {
    final now = DateTime.now();
    final currentMonthKey = AppDateUtils.monthKey(now);

    return widget.allExpenses.where((e) {
      if (_selectedCategoryId != null && e.categoryId != _selectedCategoryId) {
        return false;
      }
      switch (_scope) {
        case ExportDateScope.all:
          return true;
        case ExportDateScope.thisMonth:
          return AppDateUtils.monthKey(e.date) == currentMonthKey;
        case ExportDateScope.custom:
          if (_customRange == null) return true;
          final key = AppDateUtils.dateKey(e.date);
          final startKey = AppDateUtils.dateKey(_customRange!.start);
          final endKey = AppDateUtils.dateKey(_customRange!.end);
          return key.compareTo(startKey) >= 0 && key.compareTo(endKey) <= 0;
      }
    }).toList();
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange:
          _customRange ??
          DateTimeRange(start: DateTime(now.year, now.month, 1), end: now),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _scope = ExportDateScope.custom;
      _customRange = picked;
    });
  }

  String _scopeText(AppLocalizations l10n) {
    return switch (_scope) {
      ExportDateScope.all => l10n.scopeAllExpenses,
      ExportDateScope.thisMonth => l10n.scopeThisMonth,
      ExportDateScope.custom =>
        _customRange == null
            ? l10n.scopeCustomRange
            : '${AppDateUtils.dateKey(_customRange!.start)} - ${AppDateUtils.dateKey(_customRange!.end)}',
    };
  }

  String _categoryText(AppLocalizations l10n) {
    if (_selectedCategoryId == null) return l10n.allCategories;
    for (final cat in widget.categories) {
      if (cat.id == _selectedCategoryId) {
        return l10n.localizeCategoryName(cat.name, isDefault: cat.isDefault);
      }
    }
    return l10n.allCategories;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filtered = _filteredExpenses();
    final total = filtered.fold<double>(0.0, (sum, e) => sum + e.amount);

    return AlertDialog(
      title: Text(l10n.pdfOptionsTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.dateRangeScopeLabel,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.scopeAllExpenses),
                  selected: _scope == ExportDateScope.all,
                  onSelected: (_) =>
                      setState(() => _scope = ExportDateScope.all),
                ),
                ChoiceChip(
                  label: Text(l10n.scopeThisMonth),
                  selected: _scope == ExportDateScope.thisMonth,
                  onSelected: (_) =>
                      setState(() => _scope = ExportDateScope.thisMonth),
                ),
                ChoiceChip(
                  label: Text(l10n.scopeCustomRange),
                  selected: _scope == ExportDateScope.custom,
                  onSelected: (_) => _pickCustomRange(),
                ),
              ],
            ),
            if (_scope == ExportDateScope.custom) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickCustomRange,
                icon: const Icon(Icons.date_range, size: 18),
                label: Text(
                  _customRange == null
                      ? l10n.selectDateRangeButton
                      : '${AppDateUtils.dateKey(_customRange!.start)} - ${AppDateUtils.dateKey(_customRange!.end)}',
                ),
              ),
            ],
            const SizedBox(height: 14),
            DropdownButtonFormField<int?>(
              initialValue: _selectedCategoryId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.categoryLabel),
              items: [
                DropdownMenuItem<int?>(
                  value: null,
                  child: Text(l10n.allCategories),
                ),
                for (final cat in widget.categories)
                  DropdownMenuItem<int?>(
                    value: cat.id,
                    child: Text(
                      l10n.localizeCategoryName(
                        cat.name,
                        isDefault: cat.isDefault,
                      ),
                    ),
                  ),
              ],
              onChanged: (val) => setState(() => _selectedCategoryId = val),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ExpenseSortType>(
              initialValue: _sortType,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.sortByLabel),
              items: [
                for (final type in ExpenseSortType.values)
                  DropdownMenuItem<ExpenseSortType>(
                    value: type,
                    child: Text(l10n.sortTypeLabel(type.name)),
                  ),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _sortType = val);
              },
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                filtered.isEmpty
                    ? l10n.noExpensesToExport
                    : l10n.selectedSummaryLine(
                        filtered.length,
                        MoneyFormatter.format(
                          total,
                          currencySymbol: widget.currencySymbol,
                        ),
                      ),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
      actionsOverflowButtonSpacing: 8,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        OutlinedButton.icon(
          onPressed: filtered.isEmpty
              ? null
              : () => _confirmExport(
                  context,
                  filtered,
                  l10n,
                  PdfExportAction.saveToDevice,
                ),
          icon: const Icon(Icons.download_outlined, size: 18),
          label: Text(l10n.saveToDeviceAction),
        ),
        FilledButton.icon(
          onPressed: filtered.isEmpty
              ? null
              : () => _confirmExport(
                  context,
                  filtered,
                  l10n,
                  PdfExportAction.share,
                ),
          icon: const Icon(Icons.share_outlined, size: 18),
          label: Text(l10n.sharePdfAction),
        ),
      ],
    );
  }

  void _confirmExport(
    BuildContext context,
    List<Expense> filtered,
    AppLocalizations l10n,
    PdfExportAction action,
  ) {
    Navigator.pop(
      context,
      PdfExportSelection(
        expenses: filtered,
        sortType: _sortType,
        scopeDescription: _scopeText(l10n),
        categoryDescription: _categoryText(l10n),
        action: action,
      ),
    );
  }
}
