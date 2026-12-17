import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grocery_project/models/grocery.dart';

class GroceryForm extends StatefulWidget {
  const GroceryForm({super.key, this.groceryToEdit});

  final Grocery? groceryToEdit;

  @override
  State<GroceryForm> createState() => _GroceryFormState();
}

class _GroceryFormState extends State<GroceryForm> {
  String _enteredName = '';
  String _enteredQuantity = '';
  GroceryCategory _selectedCategory = GroceryCategory.fruit;

  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;

  bool get _isEditMode => widget.groceryToEdit != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.groceryToEdit;

    if (existing != null) {
      _enteredName = existing.name;
      _enteredQuantity = existing.quantity.toString();
      _selectedCategory = existing.category;
    }

    _nameController = TextEditingController(text: _enteredName);
    _quantityController = TextEditingController(text: _enteredQuantity);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  // Name validation (matches the W11 PDF rule: 5 chars min and contains 'ronan')
  bool get _isNameValid =>
      _enteredName.length >= 5 && _enteredName.toLowerCase().contains('ronan');

  String get _nameValidationMessage =>
      _isNameValid ? 'Valid' : '5 chars min and should contain ronan';

  Color get _nameValidationColor => _isNameValid ? Colors.green : Colors.red;

  // Quantity validation (between 5 and 10 inclusive)
  int? get _parsedQuantity => int.tryParse(_enteredQuantity);

  bool get _isQuantityValid =>
      _parsedQuantity != null && _parsedQuantity! >= 5 && _parsedQuantity! <= 10;

  String get _quantityValidationMessage =>
      _isQuantityValid ? 'Valid' : 'Quantity must be between 5 and 10';

  Color get _quantityValidationColor =>
      _isQuantityValid ? Colors.green : Colors.red;

  // Combined form validation
  bool get _isFormValid => _isNameValid && _isQuantityValid;

  void _onCreate() {
    if (!_isFormValid) return;

    final grocery = Grocery(
      id: widget.groceryToEdit?.id, // Keeps existing id when editing
      name: _enteredName,
      quantity: _parsedQuantity!,
      category: _selectedCategory,
    );

    Navigator.pop<Grocery>(context, grocery);
  }

  void _onCancel() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isEditMode ? 'Edit item' : 'Add a new item',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),

          // Title / Name field
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Title'),
            onChanged: (value) {
              setState(() {
                _enteredName = value;
              });
            },
          ),
          if (_enteredName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _nameValidationMessage,
                style: TextStyle(color: _nameValidationColor),
              ),
            ),
          const SizedBox(height: 12),

          // Quantity field
          TextField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Quantity'),
            onChanged: (value) {
              setState(() {
                _enteredQuantity = value;
              });
            },
          ),
          if (_enteredQuantity.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _quantityValidationMessage,
                style: TextStyle(color: _quantityValidationColor),
              ),
            ),
          const SizedBox(height: 12),

          // Category dropdown
          DropdownButton<GroceryCategory>(
            value: _selectedCategory,
            isExpanded: true,
            items: [
              for (final category in GroceryCategory.values)
                DropdownMenuItem<GroceryCategory>(
                  value: category,
                  child: Row(
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        color: category.color,
                      ),
                      const SizedBox(width: 8),
                      Text(category.label),
                    ],
                  ),
                ),
            ],
            onChanged: (GroceryCategory? newCategory) {
              if (newCategory == null) return;
              setState(() {
                _selectedCategory = newCategory;
              });
            },
          ),
          const SizedBox(height: 20),

          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _onCancel,
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _isFormValid ? _onCreate : null,
                child: Text(_isEditMode ? 'Save' : 'Create'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}