import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ChatRepository {
  ChatRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _db = firestore ?? FirebaseFirestore.instance,
       _storage = storage ?? FirebaseStorage.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final FirebaseStorage _storage;

  User get currentUser {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in to use chat.');
    return user;
  }

  String get uid => currentUser.uid;

  String get displayName {
    final user = currentUser;
    final name = user.displayName?.trim();
    if (name != null && name.isNotEmpty) return name.length > 60 ? name.substring(0, 60) : name;
    return 'Member ${user.uid.substring(0, 6)}';
  }

  CollectionReference<Map<String, dynamic>> get globalMessages =>
      _db.collection('globalMessages');
  CollectionReference<Map<String, dynamic>> get supportThreads =>
      _db.collection('supportThreads');
  CollectionReference<Map<String, dynamic>> get directChats =>
      _db.collection('directChats');
  CollectionReference<Map<String, dynamic>> get users => _db.collection('users');

  Future<void> ensureCurrentMemberProfile() async {
    final profile = users.doc(uid);
    if ((await profile.get()).exists) return;
    try {
      await profile.set({
        'displayName': displayName,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      // Another signed-in session may have created the profile concurrently.
      if (error.code != 'permission-denied' || !(await profile.get()).exists) rethrow;
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchGlobalMessages() =>
      globalMessages.orderBy('createdAt', descending: true).limit(100).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchSupportThreads({required bool admin}) {
    final query = admin
        ? supportThreads.orderBy('updatedAt', descending: true).limit(100)
        : supportThreads.where(FieldPath.documentId, isEqualTo: uid).limit(1);
    return query.snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchDirectChats({required bool admin}) {
    final query = admin
        ? directChats.orderBy('updatedAt', descending: true).limit(100)
        : directChats.where('participants', arrayContains: uid).orderBy('updatedAt', descending: true).limit(100);
    return query.snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchMembers() =>
      users.orderBy('displayName').limit(100).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchMessages({
    required String channel,
    required String conversationId,
  }) {
    final collection = switch (channel) {
      'global' => globalMessages,
      'support' => supportThreads.doc(conversationId).collection('messages'),
      'direct' => directChats.doc(conversationId).collection('messages'),
      _ => throw ArgumentError.value(channel, 'channel'),
    };
    return collection.orderBy('createdAt', descending: true).limit(100).snapshots();
  }

  Future<String> ensureSupportThread() async {
    final id = uid;
    final ref = supportThreads.doc(id);
    final snapshot = await ref.get();
    if (!snapshot.exists) {
      await ref.set({
        'ownerUid': id,
        'type': 'support',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'lastMessage': '',
        'lastSenderId': '',
      });
    }
    return id;
  }

  Future<String> getOrCreateDirectChat(String otherUid) async {
    if (otherUid == uid) throw ArgumentError('You cannot start a chat with yourself.');
    final existing = await directChats.where('participants', arrayContains: uid).get();
    for (final doc in existing.docs) {
      final participants = List<String>.from(doc.data()['participants'] as List? ?? const []);
      if (participants.length == 2 && participants.contains(otherUid)) return doc.id;
    }
    final participants = [uid, otherUid]..sort();
    final ref = directChats.doc();
    await ref.set({
      'type': 'direct',
      'participants': participants,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'lastMessage': '',
      'lastSenderId': '',
    });
    return ref.id;
  }

  Future<void> sendText({
    required String channel,
    required String conversationId,
    required String text,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    if (clean.length > 2000) throw ArgumentError('Messages can be at most 2,000 characters.');
    await _addMessage(channel, conversationId, {'type': 'text', 'text': clean});
  }

  Future<void> sendPhoto({
    required String channel,
    required String conversationId,
    required XFile image,
  }) async {
    final Uint8List bytes = await image.readAsBytes();
    if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) {
      throw ArgumentError('Choose an image smaller than 5 MB.');
    }
    final uid = this.uid;
    final extension = image.name.contains('.') ? image.name.split('.').last.toLowerCase() : 'jpg';
    final safeExtension = RegExp(r'^[a-z0-9]{1,8}$').hasMatch(extension) ? extension : 'jpg';
    final name = '${DateTime.now().microsecondsSinceEpoch}.$safeExtension';
    final path = switch (channel) {
      'global' => 'chat_uploads/global/$uid/$name',
      'support' => 'chat_uploads/support/$conversationId/$uid/$name',
      'direct' => 'chat_uploads/direct/$conversationId/$uid/$name',
      _ => throw ArgumentError.value(channel, 'channel'),
    };
    final contentType = _imageContentType(image.mimeType, safeExtension);
    try {
      await _storage.ref(path).putData(
        bytes,
        SettableMetadata(contentType: contentType),
      );
      await _addMessage(channel, conversationId, {
        'type': 'photo',
        'text': '',
        'photoPath': path,
      });
    } catch (_) {
      try {
        await _storage.ref(path).delete();
      } catch (_) {
        // Keep the original send error; the unreferenced object can be cleaned up later.
      }
      rethrow;
    }
  }

  String _imageContentType(String? mimeType, String extension) {
    if (mimeType != null && mimeType.startsWith('image/')) return mimeType;
    return switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'gif' => 'image/gif',
      'heic' || 'heif' => 'image/heic',
      _ => 'image/jpeg',
    };
  }

  Future<void> _addMessage(
    String channel,
    String conversationId,
    Map<String, dynamic> content,
  ) async {
    final claims = await currentUser.getIdTokenResult();
    final message = {
      ...content,
      'senderId': uid,
      'senderName': displayName,
      'senderRole': claims.claims?['admin'] == true ? 'admin' : 'member',
      'createdAt': FieldValue.serverTimestamp(),
    };
    final collection = switch (channel) {
      'global' => globalMessages,
      'support' => supportThreads.doc(conversationId).collection('messages'),
      'direct' => directChats.doc(conversationId).collection('messages'),
      _ => throw ArgumentError.value(channel, 'channel'),
    };
    await collection.add(message);
    if (channel != 'global') {
      final parent = channel == 'support'
          ? supportThreads.doc(conversationId)
          : directChats.doc(conversationId);
      await parent.update({
        'updatedAt': FieldValue.serverTimestamp(),
        'lastMessage': content['type'] == 'photo' ? 'Photo' : content['text'],
        'lastSenderId': uid,
      });
    }
  }

  Future<bool> refreshAdminClaim() async {
    final result = await currentUser.getIdTokenResult(true);
    return result.claims?['admin'] == true;
  }

}
