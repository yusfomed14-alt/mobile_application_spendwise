import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/category_icons.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/expense_validator.dart';
import '../../../budgets/presentation/providers/budget_provider.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../domain/entities/expense.dart';
import '../providers/expense_provider.dart';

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
    _amountController = TextEditingController(
      text: existing != null ? existing.amount.toStringAsFixed(2) : '',
    );
    _titleController = TextEditingController(text: existing?.title ?? '');
    _noteController = TextEditingController(text: existing?.note ?? '');
    _selectedDate = existing?.date ?? DateTime.now();

    if (existing != null) {
      _selectedCategoryId = existing.categoryId;
    } else {
      final settings = context.read<SettingsProvider>();
      final categories = context.read<CategoryProvider>().categories;
      final lastId = settings.lastCategoryId;
      if (lastId != null && categories.any((c) => c.id == lastId)) {
        _selectedCategoryId = lastId;
      } else if (categories.isNotEmpty) {
        _selectedCategoryId = categories.first.id;
      }
    }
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
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final categoryErr = ExpenseValidator.validateCategory(_selectedCategoryId);
    if (categoryErr != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(categoryErr)));
      return;
    }

    setState(() => _isSaving = true);
    final amount = double.parse(
      _amountController.text.trim().replaceAll(',', '.'),
    );
    final now = DateTime.now();
    final expense = Expense(
      id: widget.expense?.id,
      title: _titleController.text.trim(),
      amount: amount,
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
    final categories = context.watch<CategoryProvider>().categories;
    final currency = context.watch<SettingsProvider>().currencySymbol;
    if (_selectedCategoryId == null && categories.isNotEmpty) {
      _selectedCategoryId = categories.first.id;
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Expense' : 'Add Expense')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _amountController,
              autofocus: !_isEditing,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: Theme.of(context).textTheme.headlineSmall,
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixText: currency,
                hintText: '0.00',
              ),
              validator: ExpenseValidator.validateAmount,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Groceries, Coffee, Bus Pass',
              ),
              validator: ExpenseValidator.validateTitle,
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Date'),
              subtitle: Text(AppDateUtils.formatFullDate(_selectedDate)),
              trailing: TextButton(
                onPressed: _pickDate,
                child: const Text('Change'),
              ),
              onTap: _pickDate,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Category', style: Theme.of(context).textTheme.titleSmall),
                TextButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.categories),
                  child: const Text('Manage'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final Category cat in categories)
                  ChoiceChip(
                    selected: cat.id == _selectedCategoryId,
                    avatar: Icon(
                      CategoryIcons.fromKey(cat.iconKey),
                      size: 18,
                      color: Color(cat.colorValue),
                    ),
                    label: Text(cat.name),
                    onSelected: (_) {
                      setState(() => _selectedCategoryId = cat.id);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
              validator: ExpenseValidator.validateNote,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: const Icon(Icons.check),
              label: Text(_isEditing ? 'Update Expense' : 'Save Expense'),
            ),
          ],
        ),
      ),
    );
  }
}
