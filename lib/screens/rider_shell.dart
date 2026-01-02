import 'dart:async';

import 'package:flutter/material.dart';

import '../services/rider_orders_service.dart';
import '../models/order_model.dart';

import 'rider_home_screen.dart';
import 'rider_orders_screen.dart';
import 'rider_profile_screen.dart';

class RiderShell extends StatefulWidget {
  const RiderShell({super.key});

  @override
  State<RiderShell> createState() => _RiderShellState();
}

class _RiderShellState extends State<RiderShell> {
  int _index = 0;

  // 🔔 New order listener
  StreamSubscription<OrderModel?>? _pendingOrderSub;

  // 🟢 ONLINE / OFFLINE STATE (SOURCE OF TRUTH)
  bool _isOnline = true;

  String? _lastShownOrderId;

  /* -------------------------------------------------------------------------- */
  /*                                   INIT                                     */
  /* -------------------------------------------------------------------------- */

  @override
  void initState() {
    super.initState();
    _listenForNewOrders();
  }

  @override
  void dispose() {
    _pendingOrderSub?.cancel();
    super.dispose();
  }

  /* -------------------------------------------------------------------------- */
  /*                        ONLINE / OFFLINE TOGGLE                              */
  /* -------------------------------------------------------------------------- */

  void _toggleOnline(bool value) {
    setState(() {
      _isOnline = value;
    });
  }

  /* -------------------------------------------------------------------------- */
  /*                        NEW ORDER AUTO POPUP LISTENER                        */
  /* -------------------------------------------------------------------------- */

  void _listenForNewOrders() {
    _pendingOrderSub = RiderOrdersService.instance
        .latestPendingOrderStream()
        .listen((order) {
          if (!_isOnline) return;
          if (order == null) return;

          // 🔒 Prevent duplicate popups
          if (_lastShownOrderId == order.id) return;

          _lastShownOrderId = order.id;

          if (mounted) {
            _showNewOrderSheet(order);
          }
        });
  }

  /* -------------------------------------------------------------------------- */
  /*                              NEW ORDER SHEET                                */
  /* -------------------------------------------------------------------------- */

  void _showNewOrderSheet(OrderModel order) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: Icon(Icons.drag_handle, color: Colors.grey)),
              const SizedBox(height: 12),

              const Text(
                'New Order Available 🚨',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              _infoRow('Order ID', order.id),
              _infoRow('Items', '${order.items.length}'),
              _infoRow('Total', '₹${order.total.toStringAsFixed(0)}'),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text('Ignore'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _goToOrders();
                      },
                      child: const Text('View Order'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text('$label: $value', style: const TextStyle(fontSize: 14)),
    );
  }

  /* -------------------------------------------------------------------------- */
  /*                             NAVIGATION HELPERS                              */
  /* -------------------------------------------------------------------------- */

  void _goToOrders() {
    setState(() => _index = 1);
  }

  /* -------------------------------------------------------------------------- */
  /*                                   UI                                       */
  /* -------------------------------------------------------------------------- */

  @override
  Widget build(BuildContext context) {
    final pages = [
      RiderHomeScreen(
        isOnline: _isOnline,
        onToggleOnline: _toggleOnline,
        onViewOrder: _goToOrders,
      ),
      const RiderOrdersScreen(),
      const RiderProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
