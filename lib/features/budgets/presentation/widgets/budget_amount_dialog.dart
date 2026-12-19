import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/expense_validator.dart';

/// Dialog for setting or updating a monthly or category budget limit.
class BudgetAmountDialog extends StatefulWidget {
  const BudgetAmountDialog({
    super.key,
    required this.title,
    required this.currencySymbol,
    this.initialAmount,
  });

  final String title;
  final String currencySymbol;
  final double? initialAmount;

  @override
  State<BudgetAmountDialog> createState() => _BudgetAmountDialogState();
}

class _BudgetAmountDialogState extends State<BudgetAmountDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialAmount != null
          ? widget.initialAmount!.toStringAsFixed(2)
          : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Budget limit',
            prefixText: widget.currencySymbol,
            hintText: '0.00',
          ),
          validator: ExpenseValidator.validateBudgetAmount,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final amount = double.parse(
              _controller.text.trim().replaceAll(',', '.'),
            );
            Navigator.pop(context, amount);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
