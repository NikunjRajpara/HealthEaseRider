import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/rider_stats.dart';

class RiderDashboardService {
  RiderDashboardService._();
  static final instance = RiderDashboardService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<RiderStats> statsStream() {
    final rider = _auth.currentUser;

    if (rider == null) {
      return Stream.value(
        const RiderStats(pending: 0, active: 0, completed: 0),
      );
    }

    return _firestore.collection('orders').snapshots().map((snapshot) {
      int pending = 0;
      int active = 0;
      int completed = 0;

      for (final doc in snapshot.docs) {
        final data = doc.data();

        final String? status = data['status'];
        final String? riderId = data['riderId'];

        // 🟠 PENDING → doctor approved & no rider assigned
        if (status == 'doctor_approved' && riderId == null) {
          pending++;
        }

        // 🔵 ACTIVE → assigned / picked up for this rider
        if (riderId == rider.uid) {
          if (status == 'assigned' || status == 'picked_up') {
            active++;
          }

          // 🟢 COMPLETED → delivered by this rider
          if (status == 'delivered') {
            completed++;
          }
        }
      }

      return RiderStats(pending: pending, active: active, completed: completed);
    });
  }
}
