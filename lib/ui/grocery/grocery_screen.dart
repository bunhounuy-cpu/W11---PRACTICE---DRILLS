import 'package:flutter/material.dart';
import 'package:grocery_project/models/grocery.dart';
import 'package:grocery_project/service/grocery_service.dart';
import 'package:grocery_project/ui/grocery/grocery_form.dart';
import 'package:grocery_project/ui/grocery/grocery_tile.dart';

class GroceryScreen extends StatefulWidget {
  const GroceryScreen({super.key, required this.groceryService});

  final GroceryService groceryService;

  @override
  State<GroceryScreen> createState() {
    return _GroceryScreenState();
  }
}

class _GroceryScreenState extends State<GroceryScreen> {
  final Set<String> _selectedIds = {};

  bool get _isSelectionMode => _selectedIds.isNotEmpty;

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedIds.clear();
    });
  }

  void _deleteSelectedGroceries() {
    setState(() {
      for (final id in _selectedIds) {
        widget.groceryService.removeGrocery(id);
      }
      _selectedIds.clear();
    });
  }

  void onReorderGrocery(int oldIndex, int newIndex) {
    setState(() {
      widget.groceryService.reorderGrocery(oldIndex, newIndex);
    });
  }

  void onCreateGrocery() async {
    final newGrocery = await showModalBottomSheet<Grocery>(
      isScrollControlled: true,
      context: context,
      builder: (ctx) => const GroceryForm(),
    );

    if (newGrocery != null) {
      setState(() {
        widget.groceryService.addGrocery(newGrocery);
      });
    }
  }

  void onEditGrocery(Grocery grocery) async {
    final updatedGrocery = await showModalBottomSheet<Grocery>(
      isScrollControlled: true,
      context: context,
      builder: (ctx) => GroceryForm(groceryToEdit: grocery),
    );

    if (updatedGrocery != null) {
      setState(() {
        widget.groceryService.updateGrocery(updatedGrocery);
      });
    }
  }

  void onRemoveGrocery(Grocery grocery) {
    setState(() {
      widget.groceryService.removeGrocery(grocery.id);
    });
  }

  Widget get content {
    Widget content = const Center(child: Text('No items added yet.'));

    List<Grocery> allGrocery = widget.groceryService.groceries;
    if (allGrocery.isNotEmpty) {
      content = ReorderableListView.builder(
        itemCount: allGrocery.length,
        onReorderItem: onReorderGrocery,
        itemBuilder: (context, index) {
          Grocery grocery = allGrocery[index];
          final isSelected = _selectedIds.contains(grocery.id);

          return Dismissible(
            key: Key(grocery.id),
            direction: _isSelectionMode
                ? DismissDirection.none
                : DismissDirection.horizontal,
            onDismissed: (direction) {
              onRemoveGrocery(grocery);
            },
            child: GroceryTile(
              grocery: grocery,
              isSelected: isSelected,
              onLongPress: () => _toggleSelection(grocery.id),
              onTap: _isSelectionMode
                  ? () => _toggleSelection(grocery.id)
                  : () => onEditGrocery(grocery),
            ),
          );
        },
      );
    }
    return content;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _isSelectionMode
            ? IconButton(
                onPressed: _clearSelection,
                icon: const Icon(Icons.close),
              )
            : null,
        title: Text(
          _isSelectionMode
              ? '${_selectedIds.length} selected'
              : 'Your Groceries',
        ),
        actions: _isSelectionMode
            ? [
                IconButton(
                  onPressed: _deleteSelectedGroceries,
                  icon: const Icon(Icons.delete),
                ),
              ]
            : [
                IconButton(
                  onPressed: onCreateGrocery,
                  icon: const Icon(Icons.add),
                ),
              ],
      ),
      body: content,
    );
  }
}
