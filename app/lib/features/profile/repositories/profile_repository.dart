import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/repositories/auth_repository.dart';
import '../models/user_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(FirebaseFirestore.instance);
});

final userProfileProvider = StreamProvider.autoDispose
    .family<UserProfile?, String>((ref, uid) async* {
      final repository = ref.watch(profileRepositoryProvider);
      final user = ref.read(authRepositoryProvider).currentUser;

      if (user == null || user.uid != uid || !user.emailVerified) {
        throw StateError('Sesion no valida.');
      }

      await user.getIdToken(true);

      yield* repository.watchProfile(uid);
    });

class ProfileRepository {
  final FirebaseFirestore _firestore;

  ProfileRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Stream<UserProfile?> watchProfile(String uid) {
    return _users.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();

      if (data == null) {
        return null;
      }

      return UserProfile.fromMap(data);
    });
  }

  Future<void> createProfile({
    required String uid,
    required String name,
    required String email,
  }) async {
    final cleanName = name.trim();

    if (cleanName.length < 2 || cleanName.length > 80) {
      throw ArgumentError('Nombre no valido.');
    }

    final document = _users.doc(uid);

    await _firestore.runTransaction<void>((transaction) async {
      final existingProfile = await transaction.get(document);

      if (existingProfile.exists) {
        return;
      }

      final profile = UserProfile(
        uid: uid,
        name: cleanName,
        email: email,
        currency: 'HNL',
        onboardingCompleted: true,
      );

      transaction.set(document, {
        ...profile.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
