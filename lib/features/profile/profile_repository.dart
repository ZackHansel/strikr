import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ProfileRepository {
  ProfileRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _db = firestore ?? FirebaseFirestore.instance,
       _storage = storage ?? FirebaseStorage.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final FirebaseStorage _storage;

  User? get currentUser => _auth.currentUser;
  String get uid => currentUser?.uid ?? '';

  DocumentReference<Map<String, dynamic>> profileRef(String userId) =>
      _db.collection('users').doc(userId);

  CollectionReference<Map<String, dynamic>> _logs(
    String userId,
    String name,
  ) => profileRef(userId).collection(name);

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchProfile(String userId) =>
      profileRef(userId).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchWeightLogs(String userId) =>
      _logs(userId, 'weightLogs')
          .orderBy('loggedAt', descending: true)
          .limit(200)
          .snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchWorkoutLogs(String userId) =>
      _logs(userId, 'workoutLogs')
          .orderBy('loggedAt', descending: true)
          .limit(300)
          .snapshots();

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchSettings(String userId) =>
      profileRef(userId).collection('private').doc('settings').snapshots();

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchAccount(String userId) =>
      profileRef(userId).collection('private').doc('account').snapshots();

  Future<DateTime?> loadJoinDate(String userId) async {
    final snapshot = await profileRef(userId).collection('private').doc('account').get();
    final value = snapshot.data()?['joinedAt'];
    if (value is Timestamp) return value.toDate();
    return currentUser?.metadata.creationTime;
  }

  Future<void> updateJoinDate(DateTime date) async {
    final user = currentUser;
    if (user == null) throw StateError('Sign in to update your profile.');
    await profileRef(user.uid).collection('private').doc('account').set(
      {'joinedAt': Timestamp.fromDate(date)},
      SetOptions(merge: true),
    );
  }

  Future<String> loadNutritionGoal() async {
    final user = currentUser;
    if (user == null) return 'maintain';
    final snapshot = await profileRef(user.uid)
        .collection('private')
        .doc('settings')
        .get();
    final goal = snapshot.data()?['goal'];
    return const ['maintain', 'loss', 'gain'].contains(goal)
        ? goal as String
        : 'maintain';
  }

  Future<void> ensureOwnerProfile() async {
    final user = currentUser;
    if (user == null) throw StateError('Sign in to view your profile.');
    final ref = profileRef(user.uid);
    final snapshot = await ref.get();
    final data = snapshot.data() ?? <String, dynamic>{};

    // Move the old public join timestamp into the owner-only document.
    final legacyCreatedAt = data['createdAt'];
    if (legacyCreatedAt != null) {
      final joinedAt = user.metadata.creationTime == null
          ? legacyCreatedAt
          : Timestamp.fromDate(user.metadata.creationTime!);
      await ref.collection('private').doc('account').set(
        {'joinedAt': joinedAt},
        SetOptions(merge: true),
      );
      await ref.update({
        'createdAt': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    if (!snapshot.exists) {
      final displayName = user.displayName?.trim();
      await ref.set({
        'displayName': displayName == null || displayName.isEmpty
            ? 'Zenixx member'
            : displayName,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    final privateAccount = ref.collection('private').doc('account');
    final privateSnapshot = await privateAccount.get();
    if (!privateSnapshot.exists && user.metadata.creationTime != null) {
      await privateAccount.set({
        'joinedAt': Timestamp.fromDate(user.metadata.creationTime!),
      });
    }
  }

  Future<void> updateProfile({
    required String displayName,
    required int? age,
    required String? gender,
    required double? heightCm,
    required double? weightKg,
    String? nutritionGoal,
    String? photoPath,
  }) async {
    final user = currentUser;
    if (user == null) throw StateError('Sign in to edit your profile.');
    final ref = profileRef(user.uid);
    final previous = (await ref.get()).data() ?? <String, dynamic>{};
    final next = <String, dynamic>{
      'displayName': displayName.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
      'age': age ?? FieldValue.delete(),
      'gender': gender != null && gender.isNotEmpty ? gender : FieldValue.delete(),
      'heightCm': heightCm ?? FieldValue.delete(),
      'currentWeightKg': weightKg ?? FieldValue.delete(),
      if (photoPath != null) 'photoPath': photoPath,
    };
    final oldWeight = (previous['currentWeightKg'] as num?)?.toDouble();
    final existingWeightLogs = await _logs(user.uid, 'weightLogs').limit(1).get();
    final batch = _db.batch()..set(ref, next, SetOptions(merge: true));
    if (nutritionGoal != null) {
      if (!const ['maintain', 'loss', 'gain'].contains(nutritionGoal)) {
        throw ArgumentError.value(nutritionGoal, 'nutritionGoal');
      }
      batch.set(
        ref.collection('private').doc('settings'),
        {'goal': nutritionGoal},
        SetOptions(merge: true),
      );
    }
    if (weightKg != null &&
        (existingWeightLogs.docs.isEmpty || oldWeight == null || (oldWeight - weightKg).abs() >= 0.05)) {
      batch.set(_logs(user.uid, 'weightLogs').doc(), {
        'weightKg': weightKg,
        'loggedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
    try {
      await user.updateDisplayName(displayName.trim());
    } on FirebaseAuthException {
      // The Firestore profile remains the display source if Auth cannot sync now.
    }
  }

  Future<String> uploadPhoto(XFile image) async {
    final user = currentUser;
    if (user == null) throw StateError('Sign in to change your photo.');
    final Uint8List bytes = await image.readAsBytes();
    if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) {
      throw ArgumentError('Choose an image smaller than 5 MB.');
    }
    final path = 'profile_photos/${user.uid}/${DateTime.now().microsecondsSinceEpoch}.jpg';
    await _storage.ref(path).putData(
      bytes,
      SettableMetadata(contentType: image.mimeType?.startsWith('image/') == true
          ? image.mimeType
          : 'image/jpeg'),
    );
    return path;
  }

  Future<void> deletePhoto(String path) async {
    if (path.isNotEmpty) await _storage.ref(path).delete();
  }

  Future<void> addWorkoutLog({
    required String workoutName,
    required int durationMinutes,
    required int caloriesBurned,
  }) async {
    final user = currentUser;
    if (user == null) throw StateError('Sign in to log a workout.');
    await _logs(user.uid, 'workoutLogs').add({
      'workoutName': workoutName.trim(),
      'durationMinutes': durationMinutes,
      'caloriesBurned': caloriesBurned,
      'loggedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final user = currentUser;
    if (user == null) throw StateError('Sign in to change settings.');
    await profileRef(user.uid)
        .collection('private')
        .doc('settings')
        .set({'notificationsEnabled': enabled}, SetOptions(merge: true));
  }

  Future<bool> notificationsEnabled(String userId) async {
    final doc = await profileRef(userId)
        .collection('private')
        .doc('settings')
        .get();
    return doc.data()?['notificationsEnabled'] as bool? ?? true;
  }

  Future<void> deleteAccount(String password) async {
    final user = currentUser;
    if (user == null) throw StateError('No signed-in account was found.');
    final email = user.email;
    if (email == null || email.isEmpty) {
      throw StateError('Account deletion currently requires an email/password account.');
    }
    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);

    final ref = profileRef(user.uid);
    final profile = (await ref.get()).data() ?? <String, dynamic>{};
    final photoPath = profile['photoPath'] as String?;
    for (final collectionName in const ['weightLogs', 'workoutLogs']) {
      final collection = _logs(user.uid, collectionName);
      while (true) {
        final page = await collection.limit(400).get();
        if (page.docs.isEmpty) break;
        final batch = _db.batch();
        for (final doc in page.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
        if (page.docs.length < 400) break;
      }
    }

    final private = ref.collection('private');
    for (final docId in const ['account', 'settings']) {
      await private.doc(docId).delete();
    }
    await ref.delete();
    if (photoPath != null && photoPath.isNotEmpty) {
      try {
        await _storage.ref(photoPath).delete();
      } on FirebaseException catch (error) {
        if (error.code != 'object-not-found') rethrow;
      }
    }
    await user.delete();
  }
}
