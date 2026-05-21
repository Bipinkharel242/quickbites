import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CloudDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get uid => _auth.currentUser?.uid;

  Future<void> saveUserAppData({
    required List<Map<String, dynamic>> plannedMeals,
    required List<String> favoriteMeals,
    required Map<String, dynamic> weeklyPlan,
    required String userPreference,
  }) async {
    if (uid == null) return;

    await _firestore.collection('user_app_data').doc(uid).set({
      'plannedMeals': plannedMeals,
      'favoriteMeals': favoriteMeals,
      'weeklyPlan': weeklyPlan,
      'userPreference': userPreference,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> loadUserAppData() async {
    if (uid == null) return null;

    final doc = await _firestore.collection('user_app_data').doc(uid).get();

    if (!doc.exists) return null;
    return doc.data();
  }
}
