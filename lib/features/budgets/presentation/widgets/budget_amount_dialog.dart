import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/amount_input_formatter.dart';
import '../../../../core/utils/expense_validator.dart';
import '../../../../core/utils/money_formatter.dart';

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
          ? MoneyFormatter.formatInputAmount(
              widget.initialAmount!,
              currencySymbol: widget.currencySymbol,
            )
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
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textDirection: TextDirection.ltr,
          keyboardType: TextInputType.numberWithOptions(
            decimal:
                MoneyFormatter.defaultDecimalDigits(widget.currencySymbol) > 0,
          ),
          inputFormatters: [
            AmountInputFormatter(
              allowDecimal:
                  MoneyFormatter.defaultDecimalDigits(widget.currencySymbol) >
                  0,
            ),
          ],
          decoration: InputDecoration(
            labelText: l10n.budgetLimitLabel,
            prefixText: widget.currencySymbol,
            hintText:
                MoneyFormatter.defaultDecimalDigits(widget.currencySymbol) == 0
                ? '0'
                : '0.00',
          ),
          validator: (val) =>
              ExpenseValidator.validateBudgetAmount(val, l10n: l10n),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final amount = double.parse(
              _controller.text.trim().replaceAll(',', '.'),
            );
            Navigator.pop(context, amount);
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
