import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/models/message.dart';
import '../../services/firestore/firestore_docs.dart';
import 'chat_repository.dart';

/// [ChatRepository] that keeps the messages in Firestore.
///
/// Unlike bills, messages are not copied into SQLite: Firestore keeps its own
/// copy on the phone, so the last messages are shown even without internet.
class ChatRepositoryFirebase implements ChatRepository {
  ChatRepositoryFirebase(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<List<Message>> watchMessages(String houseId) =>
      FirestoreDocs.messages(_firestore, houseId)
          // Newest first, so the limit keeps the last messages...
          .orderBy('sent_at', descending: true)
          .limit(ChatRepository.messageLimit)
          .snapshots()
          // ...then turned around, because the chat shows the oldest first.
          .map(
            (snapshot) => snapshot.docs.reversed
                .map((doc) => Message.fromMap(doc.data()))
                .toList(),
          );

  @override
  Future<void> sendMessage(Message message) async {
    // Firestore shows the message in [watchMessages] at once and sends it to
    // the server when it can. We don't wait for the server, otherwise
    // sending would hang without internet.
    FirestoreDocs.messages(_firestore, message.houseId)
        .doc(message.id)
        .set(message.toMap())
        .catchError((Object error) => debugPrint('Firestore error: $error'));
  }
}
