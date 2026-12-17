import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:grocery_project/models/grocery.dart';

class GroceryForm extends StatefulWidget {
  const GroceryForm({super.key});

  @override
  State<GroceryForm> createState() => _GroceryFormState();
}

class _GroceryFormState extends State<GroceryForm> {
  String itenName = "";

  bool get showMessage => itenName.isNotEmpty;
  bool get isValueValid => itenName.length >= 5 && itenName.contains("ronan");

  String get messageText =>
      isValueValid ? "Valid" : "5 chars min and should contain ronan";

  Color get messageColor => isValueValid ? Colors.green : Colors.red;

  // TODO Task 2.1 : add the quantity state + its validation (between 5 and 10)
  String quantity = '';
  int? get _parsedQuantity => int.tryParse(quantity);
  bool get _isQuantityValid =>
      _parsedQuantity != null &&
      _parsedQuantity! >= 5 &&
      _parsedQuantity! <= 10;
  String get _quantityValidationMessage =>
      _isQuantityValid ? 'Valid' : 'Quantity must be between 5 and 10';
  Color get _quantityValidationColor =>
      _isQuantityValid ? Colors.green : Colors.red;

  // TODO Task 2.2 : add the selected category state
  GroceryCategory _selectedCategory = GroceryCategory.fruit;

  // TODO Task 2.3 : add a getter isFormValid
  bool get _isFormValid => isValueValid && _isQuantityValid;

  void onCreate() {
    // TODO Task 2.4 :
    //  1 - Create a grocery with the name, quantity and category
    final newGrocery = Grocery(
      name: itenName,
      quantity: _parsedQuantity!,
      category: _selectedCategory,
    );
    //  2 - Send it back to the GroceryScreen and close the form
    Navigator.pop<Grocery>(context, newGrocery);
  }

  void onCancel() {
    // Close the modal
    Navigator.pop(context);
  }

  void onNameChanged(String newValue) {
    setState(() {
      itenName = newValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text("Add a new item", style: TextStyle(fontSize: 20)),
          TextField(
            decoration: InputDecoration(label: Text("Title")),
            onChanged: onNameChanged,
          ),
          if (showMessage)
            Text(messageText, style: TextStyle(color: messageColor)),

          // TODO Task 2.1 : add the quantity TextField (digits only) + its message
          TextField(
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Quantity'),
            onChanged: (value) {
              setState(() {
                quantity = value;
              });
            },
          ),
          if (quantity.isNotEmpty)
            Text(
              _quantityValidationMessage,
              style: TextStyle(color: _quantityValidationColor),
            ),

          // TODO Task 2.2 : add the category DropdownButton
          DropdownButton<GroceryCategory>(
            value: _selectedCategory,
            items: [
              for (final category in GroceryCategory.values)
                DropdownMenuItem<GroceryCategory>(
                  value: category,
                  child: Row(
                    children: [
                      Container(width: 16, height: 16, color: category.color),
                      const SizedBox(width: 8),
                      Text(
                        category.label,
                      ), // Check if enum uses .label or .name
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

          Spacer(),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton(onPressed: onCancel, child: Text("Cancel")),
              SizedBox(width: 10),
              // TODO Task 2.3 : disable this button when the form is invalid
              ElevatedButton(
                onPressed: _isFormValid ? onCreate : null,
                child: Text("Create"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
