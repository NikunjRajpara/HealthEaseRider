import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/order_model.dart';

class RiderOrdersService {
  RiderOrdersService._();
  static final instance = RiderOrdersService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _riderId => _auth.currentUser!.uid;

  // ---------------------------------------------------------------------------
  // AVAILABLE ORDERS (AFTER DOCTOR APPROVAL)
  // ---------------------------------------------------------------------------
  Stream<List<OrderModel>> availableOrdersStream() {
    return _firestore
        .collection('orders')
        .where('status', isEqualTo: 'doctor_approved')
        .where('riderId', isNull: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => OrderModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  // ---------------------------------------------------------------------------
  // LATEST APPROVED ORDER (FOR AUTO POPUP)
  // ---------------------------------------------------------------------------
  Stream<OrderModel?> latestPendingOrderStream() {
    return _firestore
        .collection('orders')
        .where('status', isEqualTo: 'doctor_approved')
        .where('riderId', isNull: true)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .map((snap) {
          if (snap.docs.isEmpty) return null;
          final doc = snap.docs.first;
          return OrderModel.fromMap(doc.data(), doc.id);
        });
  }

  // ---------------------------------------------------------------------------
  // ACCEPT ORDER (TRANSACTION SAFE)
  // ---------------------------------------------------------------------------
  Future<void> acceptOrder(String orderId) async {
    final rider = _auth.currentUser;
    if (rider == null) throw Exception('Rider not logged in');

    final orderRef = _firestore.collection('orders').doc(orderId);

    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(orderRef);
      if (!snap.exists) {
        throw Exception('Order not found');
      }

      // 🔥 IMPORTANT CHANGE
      if (snap.get('status') != 'doctor_approved') {
        throw Exception('Order not available for pickup');
      }

      tx.update(orderRef, {
        'status': 'assigned',
        'riderId': rider.uid,
        'assignedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // ---------------------------------------------------------------------------
  // ACTIVE ORDER
  // ---------------------------------------------------------------------------
  Stream<OrderModel?> activeOrderStream() {
    final rider = _auth.currentUser;
    if (rider == null) return Stream.value(null);

    return _firestore
        .collection('orders')
        .where('riderId', isEqualTo: rider.uid)
        .where('status', whereIn: ['assigned', 'picked_up'])
        .limit(1)
        .snapshots()
        .map((snap) {
          if (snap.docs.isEmpty) return null;
          final doc = snap.docs.first;
          return OrderModel.fromMap(doc.data(), doc.id);
        });
  }

  // ---------------------------------------------------------------------------
  // UPDATE STATUS + EARNINGS (₹100 PER COMPLETED ORDER)
  // ---------------------------------------------------------------------------
  Future<void> updateStatus(String orderId, String status) async {
    final rider = _auth.currentUser;
    if (rider == null) throw Exception('Rider not logged in');

    final orderRef = _firestore.collection('orders').doc(orderId);
    final riderRef = _firestore.collection('riders').doc(rider.uid);

    await _firestore.runTransaction((tx) async {
      final orderSnap = await tx.get(orderRef);
      if (!orderSnap.exists) {
        throw Exception('Order not found');
      }

      final orderData = orderSnap.data() as Map<String, dynamic>;
      final alreadyCredited = orderData['earningsCredited'] == true;

      // ---------------- UPDATE ORDER STATUS ----------------
      final updateData = <String, dynamic>{'status': status};

      if (status == 'picked_up') {
        updateData['pickedUpAt'] = FieldValue.serverTimestamp();
      }

      if (status == 'delivered') {
        updateData['deliveredAt'] = FieldValue.serverTimestamp();
      }

      tx.update(orderRef, updateData);

      // ---------------- CREDIT EARNINGS ONCE ----------------
      if (status == 'delivered' && !alreadyCredited) {
        tx.set(riderRef, {
          'totalEarnings': FieldValue.increment(100),
          'totalOrdersCompleted': FieldValue.increment(1),
          'lastUpdatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        tx.update(orderRef, {'earningsCredited': true});
      }
    });
  }

  // ---------------------------------------------------------------------------
  // COMPLETED ORDERS (DELIVERED HISTORY)
  // ---------------------------------------------------------------------------
  Stream<List<OrderModel>> completedOrdersStream() {
    final rider = _auth.currentUser;

    if (rider == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('orders')
        .where('riderId', isEqualTo: rider.uid)
        .where('status', isEqualTo: 'delivered')
        .orderBy('deliveredAt', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => OrderModel.fromMap(d.data(), d.id)).toList(),
        );
  }
}
