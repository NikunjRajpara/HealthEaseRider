import 'package:flutter/material.dart';

import '../models/order_model.dart';
import '../services/rider_orders_service.dart';
import 'delivery_complete_screen.dart';

class ActiveOrderScreen extends StatelessWidget {
  final OrderModel order;

  const ActiveOrderScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Active Delivery'),
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _OrderStatusBanner(status: order.status),
            const SizedBox(height: 16),

            // 🔴 NEW: CUSTOMER + ADDRESS
            _CustomerInfoCard(order: order),
            const SizedBox(height: 16),

            _OrderSummaryCard(order: order),
            const SizedBox(height: 16),
            Expanded(child: _ItemsList(items: order.items)),
            _ActionButton(order: order),
          ],
        ),
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                                STATUS BANNER                                */
/* -------------------------------------------------------------------------- */

class _OrderStatusBanner extends StatelessWidget {
  final String status;

  const _OrderStatusBanner({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _bgColor(),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(_icon(), color: _iconColor(), size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _subtitle(),
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _title() {
    switch (status) {
      case 'assigned':
        return 'Order Assigned';
      case 'picked_up':
        return 'Order Picked Up';
      default:
        return 'Processing Order';
    }
  }

  String _subtitle() {
    switch (status) {
      case 'assigned':
        return 'Head to the store to pick up items';
      case 'picked_up':
        return 'Deliver items to the customer';
      default:
        return 'Please wait';
    }
  }

  IconData _icon() {
    switch (status) {
      case 'assigned':
        return Icons.storefront;
      case 'picked_up':
        return Icons.delivery_dining;
      default:
        return Icons.hourglass_top;
    }
  }

  Color _iconColor() {
    switch (status) {
      case 'assigned':
        return Colors.orange;
      case 'picked_up':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Color _bgColor() {
    switch (status) {
      case 'assigned':
        return Colors.orange.shade50;
      case 'picked_up':
        return Colors.blue.shade50;
      default:
        return Colors.grey.shade200;
    }
  }
}

/* -------------------------------------------------------------------------- */
/*                        CUSTOMER + ADDRESS CARD                               */
/* -------------------------------------------------------------------------- */

class _CustomerInfoCard extends StatelessWidget {
  final OrderModel order;

  const _CustomerInfoCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Delivery Details',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.person, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.customerName.isNotEmpty
                        ? order.customerName
                        : 'Customer',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    (order.deliveryAddress ?? '').isNotEmpty
                        ? order.deliveryAddress!
                        : 'Delivery address not available',

                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                              ORDER SUMMARY                                  */
/* -------------------------------------------------------------------------- */

class _OrderSummaryCard extends StatelessWidget {
  final OrderModel order;

  const _OrderSummaryCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order #${order.id}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.items.length} items',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                Text(
                  '₹${order.total.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                                  ITEMS                                      */
/* -------------------------------------------------------------------------- */

class _ItemsList extends StatelessWidget {
  final List items;

  const _ItemsList({required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListView.separated(
        padding: const EdgeInsets.all(8),
        itemCount: items.length,
        separatorBuilder: (_, __) => Divider(color: Colors.grey.shade300),
        itemBuilder: (_, i) {
          final item = items[i];
          return ListTile(
            leading: const Icon(Icons.check_circle_outline),
            title: Text(item.name),
            trailing: Text(
              'x${item.qty}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          );
        },
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                              ACTION BUTTON                                  */
/* -------------------------------------------------------------------------- */

class _ActionButton extends StatelessWidget {
  final OrderModel order;

  const _ActionButton({required this.order});

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;
    VoidCallback? onPressed;

    if (order.status == 'assigned') {
      label = 'Mark as Picked Up';
      color = Colors.orange;
      onPressed = () async {
        await RiderOrdersService.instance.updateStatus(order.id, 'picked_up');
      };
    } else if (order.status == 'picked_up') {
      label = 'Mark as Delivered';
      color = Colors.green;
      onPressed = () async {
        await RiderOrdersService.instance.updateStatus(order.id, 'delivered');

        if (!context.mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DeliveryCompleteScreen()),
        );
      };
    } else {
      label = 'Processing...';
      color = Colors.grey;
      onPressed = null;
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(label, style: const TextStyle(fontSize: 16)),
        ),
      ),
    );
  }
}
