import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NewOrderScreen extends StatefulWidget {
  const NewOrderScreen({super.key});

  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  final tableController = TextEditingController();
  final Map<String, int> quantities = {};

  double total = 0;

  void calculateTotal(List<QueryDocumentSnapshot> menuDocs) {
    double sum = 0;

    for (final doc in menuDocs) {
      final data = doc.data() as Map<String, dynamic>;
      final qty = quantities[doc.id] ?? 0;
      final price = (data['price'] as num).toDouble();
      sum += price * qty;
    }

    setState(() {
      total = sum;
    });
  }

  Future<void> saveOrder(List<QueryDocumentSnapshot> menuDocs) async {
    final tableNo = tableController.text.trim();

    if (tableNo.isEmpty || total <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter table number and select items')),
      );
      return;
    }

    final orderRef = await FirebaseFirestore.instance.collection('orders').add({
      'table_no': tableNo,
      'status': 'Pending',
      'total': total,
      'created_at': Timestamp.now(),
    });

    for (final doc in menuDocs) {
      final qty = quantities[doc.id] ?? 0;

      if (qty > 0) {
        final data = doc.data() as Map<String, dynamic>;

        await FirebaseFirestore.instance.collection('order_items').add({
          'order_id': orderRef.id,
          'menu_item_id': doc.id,
          'name_snapshot': data['name'],
          'price_snapshot': data['price'],
          'quantity': qty,
        });
      }
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    tableController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final menuRef = FirebaseFirestore.instance
        .collection('menu_items')
        .where('available', isEqualTo: true);

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Order'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: menuRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final menuDocs = snapshot.data!.docs;

          if (menuDocs.isEmpty) {
            return const Center(child: Text('No available menu items'));
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: tableController,
                  decoration: const InputDecoration(
                    labelText: 'Table Number',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: menuDocs.length,
                  itemBuilder: (context, index) {
                    final doc = menuDocs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final qty = quantities[doc.id] ?? 0;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        title: Text(data['name']),
                        subtitle: Text(
                          '${data['category']} • RM ${(data['price'] as num).toStringAsFixed(2)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: qty > 0
                                  ? () {
                                      setState(() {
                                        quantities[doc.id] = qty - 1;
                                      });
                                      calculateTotal(menuDocs);
                                    }
                                  : null,
                            ),
                            Text('$qty'),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () {
                                setState(() {
                                  quantities[doc.id] = qty + 1;
                                });
                                calculateTotal(menuDocs);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'Total: RM ${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => saveOrder(menuDocs),
                        child: const Text('Save Order'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
