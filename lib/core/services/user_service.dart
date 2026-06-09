import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all users
  Stream<List<UserModel>> getUsers() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserModel.fromFirestore(doc))
            .toList());
  }

  // Get cashiers only
  Stream<List<UserModel>> getCashiers() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'cashier')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserModel.fromFirestore(doc))
            .toList());
  }

  // Get user by ID
  Future<UserModel?> getUserById(String id) async {
    final doc = await _firestore.collection('users').doc(id).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  // Update user
  Future<void> updateUser(String id, {
    String? name,
    bool? isActive,
  }) async {
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (isActive != null) updates['isActive'] = isActive;

    if (updates.isNotEmpty) {
      await _firestore.collection('users').doc(id).update(updates);
    }
  }

  // Toggle user active status
  Future<void> toggleUserStatus(String id, bool isActive) async {
    await _firestore.collection('users').doc(id).update({
      'isActive': isActive,
    });
  }

  // Delete user
  Future<void> deleteUser(String id) async {
    await _firestore.collection('users').doc(id).delete();
  }
}
