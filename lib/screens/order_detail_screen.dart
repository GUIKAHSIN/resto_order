import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
  });

  String getNextStatus(String currentStatus) {
    if (currentStatus == 'Pending') return 'Preparing';
    if (currentStatus == 'Preparing') return 'Served';
    if (currentStatus == 'Served') return 'Paid';
    return 'Paid';
  }

  Future<void> advanceStatus(String currentStatus) async {
    final nextStatus = getNextStatus(currentStatus);

    await FirebaseFirestore.instance
        .collection('orders')
        .doc(orderId)
        .update({'status': nextStatus});
  }

  Future<void> cancelOrder(BuildContext context) async {
    final items = await FirebaseFirestore.instance
        .collection('order_items')
        .where('order_id', isEqualTo: orderId)
        .get();

    for (final item in items.docs) {
      await item.reference.delete();
    }

    await FirebaseFirestore.instance.collection('orders').doc(orderId).delete();

    if (context.mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderRef =
        FirebaseFirestore.instance.collection('orders').doc(orderId);

    final itemsRef = FirebaseFirestore.instance
        .collection('order_items')
        .where('order_id', isEqualTo: orderId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Detail'),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: orderRef.snapshots(),
        builder: (context, orderSnapshot) {
          if (orderSnapshot.hasError) {
            return const Center(child: Text('Something went wrong'));
          }

          if (orderSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!orderSnapshot.hasData || !orderSnapshot.data!.exists) {
            return const Center(child: Text('Order not found'));
          }

          final orderData =
              orderSnapshot.data!.data() as Map<String, dynamic>;

          final status = orderData['status'];
          final total = (orderData['total'] as num).toDouble();

          return StreamBuilder<QuerySnapshot>(
            stream: itemsRef.snapshots(),
            builder: (context, itemSnapshot) {
              if (itemSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final items = itemSnapshot.data!.docs;

              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Card(
                      child: ListTile(
                        title: Text('Table ${orderData['table_no']}'),
                        subtitle: Text('Status: $status'),
                        trailing: Text(
                          'RM ${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Items',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final data =
                              items[index].data() as Map<String, dynamic>;

                          final price =
                              (data['price_snapshot'] as num).toDouble();
                          final qty = data['quantity'] as int;
                          final subtotal = price * qty;

                          return Card(
                            child: ListTile(
                              title: Text(data['name_snapshot']),
                              subtitle: Text(
                                'RM ${price.toStringAsFixed(2)} x $qty',
                              ),
                              trailing: status == 'Pending'
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.remove),
                                          onPressed: qty > 1
                                              ? () async {
                                                  final newQty = qty - 1;
                                                  await items[index].reference.update({
                                                    'quantity': newQty,
                                                  });

                                                  await orderRef.update({
                                                    'total': total - price,
                                                  });
                                                }
                                              : null,
                                        ),
                                        Text('$qty'),
                                        IconButton(
                                          icon: const Icon(Icons.add),
                                          onPressed: () async {
                                            final newQty = qty + 1;
                                            await items[index].reference.update({
                                              'quantity': newQty,
                                            });

                                            await orderRef.update({
                                              'total': total + price,
                                            });
                                          },
                                        ),
                                      ],
                                    )
                                  : Text(
                                      'RM ${subtotal.toStringAsFixed(2)}',
                                    ),
                            ),
                          );
                        },
                      ),
                    ),
                    if (status != 'Paid')
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () async {
                            final nextStatus = getNextStatus(status);

                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: const Text('Confirm Status Update'),
                                  content: Text(
                                    'Are you sure you want to change this order from $status to $nextStatus?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text('Confirm'),
                                    ),
                                  ],
                                );
                              },
                            );

                            if (confirm == true) {
                              await advanceStatus(status);
                            }
                          },
                          child: Text(
                            'Advance to ${getNextStatus(status)}',
                          ),
                        ),                
                      ),
                    if (status == 'Pending') ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: const Text('Confirm Cancellation'),
                                  content: const Text(
                                    'Are you sure you want to cancel this order? This action cannot be undone.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('No'),
                                    ),
                                    FilledButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: Colors.red,
                                      ),
                                      child: const Text('Yes, Cancel'),
                                    ),
                                  ],
                                );
                              },
                            );

                            if (confirm == true) {
                              await cancelOrder(context);
                            }
                          },
                          child: const Text('Cancel Order'),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}


