import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/category_icons.dart';
import '../../../../core/utils/expense_validator.dart';
import '../../domain/entities/category.dart';

/// Dialog for creating or editing a custom category.
class CategoryFormDialog extends StatefulWidget {
  const CategoryFormDialog({super.key, this.existing});

  final Category? existing;

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _iconKey;
  late int _colorValue;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _iconKey = widget.existing?.iconKey ?? 'coffee';
    _colorValue =
        widget.existing?.colorValue ?? CategoryIcons.paletteColorValues.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(
        widget.existing == null ? l10n.newCategory : l10n.editCategory,
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.categoryNameLabel),
                validator: (val) =>
                    ExpenseValidator.validateCategoryName(val, l10n: l10n),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.iconLabel,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in CategoryIcons.iconMap.entries)
                    ChoiceChip(
                      selected: entry.key == _iconKey,
                      label: Icon(entry.value, size: 20),
                      onSelected: (_) => setState(() => _iconKey = entry.key),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                l10n.colorLabel,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final colorVal in CategoryIcons.paletteColorValues)
                    InkWell(
                      onTap: () => setState(() => _colorValue = colorVal),
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: Color(colorVal),
                        child: _colorValue == colorVal
                            ? const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ],
          ),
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
            Navigator.pop(context, (
              name: _nameController.text.trim(),
              iconKey: _iconKey,
              colorValue: _colorValue,
            ));
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
