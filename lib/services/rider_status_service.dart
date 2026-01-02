import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RiderStatusService {
  RiderStatusService._();
  static final instance = RiderStatusService._();

  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _riderId => _auth.currentUser!.uid;

  /// 🔄 Online / Offline stream
  Stream<bool> onlineStatusStream() {
    return _firestore.collection('riders').doc(_riderId).snapshots().map((doc) {
      if (!doc.exists) return false;
      return doc.data()?['isOnline'] ?? false;
    });
  }

  /// ✅ Set online
  Future<void> goOnline() async {
    await _firestore.collection('riders').doc(_riderId).set({
      'isOnline': true,
      'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// ❌ Set offline
  Future<void> goOffline() async {
    await _firestore.collection('riders').doc(_riderId).set({
      'isOnline': false,
      'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
