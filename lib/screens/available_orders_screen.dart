import 'package:flutter/material.dart';
import '../services/rider_orders_service.dart';
import '../models/order_model.dart';
import '../widgets/order_card.dart';

class AvailableOrdersScreen extends StatelessWidget {
  const AvailableOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<OrderModel>>(
      stream: RiderOrdersService.instance.availableOrdersStream(),
      builder: (context, snapshot) {
        // ---------------- LOADING ----------------
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        // ---------------- ERROR ----------------
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Failed to load orders\n${snapshot.error}',
              textAlign: TextAlign.center,
            ),
          );
        }

        final orders = snapshot.data ?? [];

        // ---------------- EMPTY ----------------
        if (orders.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: Text(
                'No orders available right now',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        // ---------------- LIST ----------------
        return ListView.separated(
          physics: const NeverScrollableScrollPhysics(), // ✅ KEY FIX
          shrinkWrap: true, // ✅ KEY FIX
          itemCount: orders.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final order = orders[i];
            return OrderCard(
              order: order,
              onAccept: () async {
                await RiderOrdersService.instance.acceptOrder(order.id);
              },
            );
          },
        );
      },
    );
  }
}
