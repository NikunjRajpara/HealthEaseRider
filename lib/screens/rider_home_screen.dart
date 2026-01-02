import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/order_model.dart';
import '../models/rider_stats.dart';
import '../widgets/rider_live_map.dart';

import '../services/rider_orders_service.dart';
import '../services/rider_dashboard_service.dart';

import 'active_order_screen.dart';
import 'available_orders_screen.dart';
import 'rider_profile_screen.dart';

import '../widgets/status_card.dart';

class RiderHomeScreen extends StatelessWidget {
  final bool isOnline;
  final ValueChanged<bool> onToggleOnline;
  final VoidCallback onViewOrder;

  const RiderHomeScreen({
    super.key,
    required this.isOnline,
    required this.onToggleOnline,
    required this.onViewOrder,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<OrderModel?>(
      stream: RiderOrdersService.instance.activeOrderStream(),
      builder: (context, snap) {
        // 🔴 ACTIVE ORDER → FULL SCREEN
        if (snap.hasData && snap.data != null) {
          return ActiveOrderScreen(order: snap.data!);
        }

        // 🟢 DASHBOARD
        return Scaffold(
          backgroundColor: const Color(0xFFF6F7FB),
          appBar: _appBar(context),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _WelcomeCard(isOnline: isOnline, onToggleOnline: onToggleOnline),
              const SizedBox(height: 16),

              const SizedBox(height: 200, child: RiderLiveMap()),

              const SizedBox(height: 20),

              const _StatsSection(),
              const SizedBox(height: 24),

              const _SectionHeader(
                title: 'Available Orders',
                subtitle: 'Accept orders and start earning',
              ),
              const SizedBox(height: 12),

              const AvailableOrdersScreen(),
            ],
          ),
        );
      },
    );
  }

  /* -------------------------------------------------------------------------- */
  /*                                  APP BAR                                   */
  /* -------------------------------------------------------------------------- */

  AppBar _appBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      title: const Text(
        'Dashboard',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.person_outline),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RiderProfileScreen()),
            );
          },
        ),
      ],
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                              WELCOME / STATUS                                */
/* -------------------------------------------------------------------------- */

class _WelcomeCard extends StatelessWidget {
  final bool isOnline;
  final ValueChanged<bool> onToggleOnline;

  const _WelcomeCard({required this.isOnline, required this.onToggleOnline});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.primary.withOpacity(0.85),
          ],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back 👋',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 6),
                Text(
                  user?.email ?? 'Rider',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Switch(
                      value: isOnline,
                      activeColor: Colors.white,
                      onChanged: onToggleOnline,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isOnline ? 'You are Online' : 'You are Offline',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.delivery_dining_rounded,
            color: Colors.white,
            size: 56,
          ),
        ],
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                                MAP PREVIEW                                  */
/* -------------------------------------------------------------------------- */

class _MapPreviewCard extends StatelessWidget {
  const _MapPreviewCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.grey.shade200,
          ),
          child: const Icon(Icons.map_outlined, size: 48, color: Colors.grey),
        ),
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                               STATS SECTION                                 */
/* -------------------------------------------------------------------------- */

class _StatsSection extends StatelessWidget {
  const _StatsSection();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<RiderStats>(
      stream: RiderDashboardService.instance.statsStream(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const SizedBox(height: 90);
        }

        final stats = snap.data!;

        return Row(
          children: [
            Expanded(
              child: StatusCard(
                label: 'Pending',
                count: stats.pending,
                color: Colors.orange,
                icon: Icons.pending_actions,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatusCard(
                label: 'Active',
                count: stats.active,
                color: Colors.blue,
                icon: Icons.local_shipping_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatusCard(
                label: 'Completed',
                count: stats.completed,
                color: Colors.green,
                icon: Icons.check_circle_outline,
              ),
            ),
          ],
        );
      },
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                               SECTION HEADER                                */
/* -------------------------------------------------------------------------- */

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(color: Colors.grey.shade600)),
      ],
    );
  }
}
