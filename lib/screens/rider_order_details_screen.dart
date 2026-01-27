import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/rider_orders_service.dart';

class RiderOrderDetailsScreen extends StatelessWidget {
  final OrderModel order;

  const RiderOrderDetailsScreen({super.key, required this.order});

  bool get _isAssigned => order.status == 'assigned';
  bool get _isPickedUp => order.status == 'picked_up';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(title: const Text('Order Details'), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
        child: Column(
          children: [
            // ---------------- CUSTOMER INFO ----------------
            _SectionCard(
              title: 'Customer Information',
              child: Row(
                children: [
                  const CircleAvatar(radius: 22, child: Icon(Icons.person)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      order.customerName.isNotEmpty
                          ? order.customerName
                          : 'Customer',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ---------------- ORDER SUMMARY ----------------
            _SectionCard(
              title: 'Order Summary',
              child: Column(
                children: [
                  for (final item in order.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(child: Text(item.name)),
                          Text('x${item.qty}'),
                        ],
                      ),
                    ),
                  const Divider(),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Total Amount',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        '₹${order.total.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ---------------- DELIVERY ----------------
            _SectionCard(
              title: 'Delivery Address',
              trailing: Icons.location_on,
              child: Text(
                order.deliveryAddress.isNotEmpty
                    ? order.deliveryAddress
                    : 'Delivery address not available',
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ),
          ],
        ),
      ),

      // ---------------- ACTION BUTTONS ----------------
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: _buildActionButtons(context),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    // ORDER JUST ASSIGNED → PICK UP
    if (_isAssigned) {
      return FilledButton(
        onPressed: () async {
          await RiderOrdersService.instance.updateStatus(order.id, 'picked_up');

          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Order marked as picked up')),
          );

          Navigator.pop(context);
        },
        child: const Text('Mark as Picked Up'),
      );
    }

    // ORDER PICKED UP → DELIVER
    if (_isPickedUp) {
      return FilledButton(
        onPressed: () async {
          await RiderOrdersService.instance.updateStatus(order.id, 'delivered');

          if (!context.mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Order delivered successfully')),
          );

          Navigator.pop(context);
        },
        child: const Text('Mark as Delivered'),
      );
    }

    // FALLBACK
    return OutlinedButton(
      onPressed: () => Navigator.pop(context),
      child: const Text('Back'),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final IconData? trailing;

  const _SectionCard({required this.title, required this.child, this.trailing});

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
            Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                if (trailing != null)
                  Icon(trailing, size: 18, color: Colors.red),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
