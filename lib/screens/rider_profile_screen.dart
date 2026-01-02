import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RiderProfileScreen extends StatelessWidget {
  const RiderProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final riderRef = FirebaseFirestore.instance
        .collection('riders')
        .doc(user.uid);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(title: const Text('My Profile'), elevation: 0),
      body: StreamBuilder<DocumentSnapshot>(
        stream: riderRef.snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snap.data!.data() as Map<String, dynamic>? ?? {};
          final deliveries = data['totalOrdersCompleted'] ?? 0;
          final earnings = data['totalEarnings'] ?? 0;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _ProfileHeader(user: user),
              const SizedBox(height: 24),

              _StatsRow(deliveries: deliveries, earnings: earnings),

              const SizedBox(height: 24),

              _MenuCard(
                icon: Icons.history,
                title: 'Delivery History',
                subtitle: 'View completed deliveries',
                onTap: () {},
              ),
              _MenuCard(
                icon: Icons.support_agent,
                title: 'Support',
                subtitle: 'Get help or report an issue',
                onTap: () {},
              ),
              _MenuCard(
                icon: Icons.info_outline,
                title: 'About',
                subtitle: 'App version & info',
                onTap: () {},
              ),

              const SizedBox(height: 24),
              _LogoutButton(context),
            ],
          );
        },
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                               PROFILE HEADER                                */
/* -------------------------------------------------------------------------- */

class _ProfileHeader extends StatelessWidget {
  final User user;

  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: Colors.green.shade100,
              child: const Icon(Icons.person, size: 36, color: Colors.green),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                user.email ?? 'Rider',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                                  STATS                                      */
/* -------------------------------------------------------------------------- */

class _StatsRow extends StatelessWidget {
  final int deliveries;
  final int earnings;

  const _StatsRow({required this.deliveries, required this.earnings});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatTile(title: 'Deliveries', value: '$deliveries'),
        const SizedBox(width: 12),
        _StatTile(title: 'Earnings', value: '₹$earnings'),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String title;
  final String value;

  const _StatTile({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(title, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                                 MENU ITEM                                   */
/* -------------------------------------------------------------------------- */

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: Colors.green),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

/* -------------------------------------------------------------------------- */
/*                                  LOGOUT                                     */
/* -------------------------------------------------------------------------- */

Widget _LogoutButton(BuildContext context) {
  return SizedBox(
    width: double.infinity,
    height: 52,
    child: FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: Colors.red.shade50,
        foregroundColor: Colors.red,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: () async {
        await FirebaseAuth.instance.signOut();
        Navigator.pop(context);
      },
      child: const Text(
        'Logout',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
  );
}
