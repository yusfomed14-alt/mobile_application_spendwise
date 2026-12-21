import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/amount_input_formatter.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/expense_validator.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../budgets/presentation/providers/budget_provider.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../domain/entities/expense.dart';
import '../providers/expense_provider.dart';
import '../widgets/category_chip_selector.dart';

/// Fast-entry form for creating or editing an expense.
class AddEditExpenseScreen extends StatefulWidget {
  const AddEditExpenseScreen({super.key, this.expense});

  final Expense? expense;

  @override
  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;

  late DateTime _selectedDate;
  int? _selectedCategoryId;
  bool _isSaving = false;

  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.expense;
    final currency = context.read<SettingsProvider>().currencySymbol;
    _amountController = TextEditingController(
      text: existing != null
          ? MoneyFormatter.formatInputAmount(
              existing.amount,
              currencySymbol: currency,
            )
          : '',
    );
    _titleController = TextEditingController(text: existing?.title ?? '');
    _noteController = TextEditingController(text: existing?.note ?? '');
    _selectedDate = existing?.date ?? DateTime.now();
    _selectedCategoryId = _resolveInitialCategory(existing);
  }

  int? _resolveInitialCategory(Expense? existing) {
    if (existing != null) return existing.categoryId;
    final lastId = context.read<SettingsProvider>().lastCategoryId;
    final categories = context.read<CategoryProvider>().categories;
    if (lastId != null && categories.any((c) => c.id == lastId)) return lastId;
    return categories.isNotEmpty ? categories.first.id : null;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (!_formKey.currentState!.validate()) return;
    final categoryErr = ExpenseValidator.validateCategory(
      _selectedCategoryId,
      l10n: l10n,
    );
    if (categoryErr != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(categoryErr)));
      return;
    }

    setState(() => _isSaving = true);
    final now = DateTime.now();
    final expense = Expense(
      id: widget.expense?.id,
      title: _titleController.text.trim(),
      amount: double.parse(_amountController.text.trim().replaceAll(',', '.')),
      categoryId: _selectedCategoryId!,
      date: _selectedDate,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      createdAt: widget.expense?.createdAt ?? now,
      updatedAt: now,
    );

    final expenseProvider = context.read<ExpenseProvider>();
    final budgetProvider = context.read<BudgetProvider>();
    final settingsProvider = context.read<SettingsProvider>();
    final error = _isEditing
        ? await expenseProvider.updateExpense(expense)
        : await expenseProvider.addExpense(expense);

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    await settingsProvider.setLastCategoryId(_selectedCategoryId!);
    await budgetProvider.loadBudgets(expenseProvider.selectedMonthKey);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final categories = context.watch<CategoryProvider>().categories;
    final currency = context.watch<SettingsProvider>().currencySymbol;
    _selectedCategoryId ??= categories.isNotEmpty ? categories.first.id : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editExpense : l10n.addExpense),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _amountController,
              autofocus: !_isEditing,
              textDirection: TextDirection.ltr,
              keyboardType: TextInputType.numberWithOptions(
                decimal: MoneyFormatter.defaultDecimalDigits(currency) > 0,
              ),
              inputFormatters: [
                AmountInputFormatter(
                  allowDecimal:
                      MoneyFormatter.defaultDecimalDigits(currency) > 0,
                ),
              ],
              style: Theme.of(context).textTheme.headlineSmall,
              decoration: InputDecoration(
                labelText: l10n.amountLabel,
                prefixText: currency,
                hintText: MoneyFormatter.defaultDecimalDigits(currency) == 0
                    ? '0'
                    : '0.00',
              ),
              validator: (val) =>
                  ExpenseValidator.validateAmount(val, l10n: l10n),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.titleLabel,
                hintText: l10n.titleHint,
              ),
              validator: (val) =>
                  ExpenseValidator.validateTitle(val, l10n: l10n),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: Text(l10n.dateLabel),
              subtitle: Text(
                AppDateUtils.formatFullDate(
                  _selectedDate,
                  languageCode: l10n.languageCode,
                ),
              ),
              trailing: TextButton(
                onPressed: _pickDate,
                child: Text(l10n.change),
              ),
              onTap: _pickDate,
            ),
            const SizedBox(height: 8),
            CategoryChipSelector(
              categories: categories,
              selectedCategoryId: _selectedCategoryId,
              onSelected: (id) => setState(() => _selectedCategoryId = id),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.noteOptionalLabel),
              validator: (val) =>
                  ExpenseValidator.validateNote(val, l10n: l10n),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: const Icon(Icons.check),
              label: Text(_isEditing ? l10n.updateExpense : l10n.saveExpense),
            ),
          ],
        ),
      ),
    );
  }
}
