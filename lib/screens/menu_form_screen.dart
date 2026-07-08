import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MenuFormScreen extends StatefulWidget {
  final String? docId;
  final Map<String, dynamic>? existingData;

  const MenuFormScreen({
    super.key,
    this.docId,
    this.existingData,
  });

  @override
  State<MenuFormScreen> createState() => _MenuFormScreenState();
}

class _MenuFormScreenState extends State<MenuFormScreen> {
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final categoryController = TextEditingController();
  bool available = true;

  final CollectionReference menuItems =
      FirebaseFirestore.instance.collection('menu_items');

  @override
  void initState() {
    super.initState();

    if (widget.existingData != null) {
      nameController.text = widget.existingData!['name'];
      priceController.text = widget.existingData!['price'].toString();
      categoryController.text = widget.existingData!['category'];
      available = widget.existingData!['available'] ?? true;
    }
  }

  Future<void> saveMenuItem() async {
    final name = nameController.text.trim();
    final price = double.tryParse(priceController.text.trim()) ?? 0;
    final category = categoryController.text.trim();

    if (name.isEmpty || category.isEmpty || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields correctly')),
      );
      return;
    }

    final data = {
      'name': name,
      'price': price,
      'category': category,
      'available': available,
    };

    if (widget.docId == null) {
      await menuItems.add(data);
    } else {
      await menuItems.doc(widget.docId).update(data);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.docId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Menu Item' : 'Add Menu Item'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Item Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Price',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Available'),
              value: available,
              onChanged: (value) {
                setState(() {
                  available = value;
                });
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: saveMenuItem,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}