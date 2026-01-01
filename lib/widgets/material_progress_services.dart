import 'package:cloud_firestore/cloud_firestore.dart';

class MaterialProgressService {
  static Future<void> completeMaterial({
    required String userId,
    required String materialId,
    required int xp,
    required String badge,
  }) async {
    final firestore = FirebaseFirestore.instance;

    final userRef = firestore.collection('users').doc(userId);
    final materialRef = firestore
        .collection('user_materials')
        .doc(userId)
        .collection('materials')
        .doc(materialId);

    final batch = firestore.batch();

    batch.set(materialRef, {
      'completed': true,
      'earned_xp': xp,
      'earned_badge': badge,
      'completed_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    batch.set(userRef, {
      'total_xp': FieldValue.increment(xp),
      'badges': FieldValue.arrayUnion([badge]),
    }, SetOptions(merge: true));

    await batch.commit();
  }
}
