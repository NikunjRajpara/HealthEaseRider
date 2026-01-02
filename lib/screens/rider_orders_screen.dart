import 'package:flutter/material.dart';

import '../models/order_model.dart';
import '../services/rider_orders_service.dart';
import 'active_order_screen.dart';

class RiderOrdersScreen extends StatelessWidget {
  const RiderOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders'), centerTitle: true),
      body: StreamBuilder<List<OrderModel>>(
        stream: RiderOrdersService.instance.availableOrdersStream(),
        builder: (context, pendingSnap) {
          if (pendingSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (pendingSnap.hasError) {
            return Center(
              child: Text(
                'Error loading pending orders\n${pendingSnap.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          final pendingOrders = pendingSnap.data ?? [];

          return StreamBuilder<OrderModel?>(
            stream: RiderOrdersService.instance.activeOrderStream(),
            builder: (context, activeSnap) {
              final activeOrder = activeSnap.data;

              return StreamBuilder<List<OrderModel>>(
                stream: RiderOrdersService.instance.completedOrdersStream(),
                builder: (context, completedSnap) {
                  if (completedSnap.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (completedSnap.hasError) {
                    return Center(
                      child: Text(
                        'Error loading completed orders\n${completedSnap.error}',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  final completedOrders = completedSnap.data ?? [];

                  if (pendingOrders.isEmpty &&
                      activeOrder == null &&
                      completedOrders.isEmpty) {
                    return const Center(child: Text('No orders found'));
                  }

                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // ---------------- PENDING ----------------
                      if (pendingOrders.isNotEmpty) ...[
                        const _SectionHeader('Pending Orders'),
                        const SizedBox(height: 8),
                        ...pendingOrders.map(
                          (o) => _OrderTile(
                            order: o,
                            color: Colors.orange,
                            actionLabel: 'Accept',
                            onPressed: () async {
                              await RiderOrdersService.instance.acceptOrder(
                                o.id,
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // ---------------- ACTIVE ----------------
                      if (activeOrder != null) ...[
                        const _SectionHeader('Active Order'),
                        const SizedBox(height: 8),
                        _OrderTile(
                          order: activeOrder,
                          color: Colors.blue,
                          actionLabel: 'View',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ActiveOrderScreen(order: activeOrder),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                      ],

                      // ---------------- COMPLETED ----------------
                      if (completedOrders.isNotEmpty) ...[
                        const _SectionHeader('Completed Orders'),
                        const SizedBox(height: 8),
                        ...completedOrders.map(
                          (o) => _OrderTile(order: o, color: Colors.green),
                        ),
                      ],
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                                  UI                                        */
/* -------------------------------------------------------------------------- */

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final OrderModel order;
  final Color color;
  final String? actionLabel;
  final VoidCallback? onPressed;

  const _OrderTile({
    required this.order,
    required this.color,
    this.actionLabel,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        title: Text(
          'Order #${order.id}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${order.customerName} • ${order.items.length} items • ₹${order.total.toStringAsFixed(0)}',
        ),
        trailing: actionLabel != null
            ? FilledButton(
                onPressed: onPressed,
                style: FilledButton.styleFrom(backgroundColor: color),
                child: Text(actionLabel!),
              )
            : Icon(Icons.check_circle, color: color),
      ),
    );
  }
}
