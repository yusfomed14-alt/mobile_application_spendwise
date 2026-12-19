import 'package:material_ui/material_ui.dart';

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
    return AlertDialog(
      title: Text(widget.existing == null ? 'New Category' : 'Edit Category'),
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
                decoration: const InputDecoration(labelText: 'Category name'),
                validator: ExpenseValidator.validateCategoryName,
              ),
              const SizedBox(height: 16),
              Text('Icon', style: Theme.of(context).textTheme.labelLarge),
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
              Text('Color', style: Theme.of(context).textTheme.labelLarge),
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
          child: const Text('Cancel'),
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
          child: const Text('Save'),
        ),
      ],
    );
  }
}
