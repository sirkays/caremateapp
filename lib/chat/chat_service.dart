import 'package:caremate/models/message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<List<Map<String, dynamic>>> getUsersStream(String uid) {
    return _firestore
        .collectionGroup("messages") // Fetch messages from all chat_rooms
        .snapshots()
        .asyncMap((snapshot) async {
      Set<String> userIds = {};

      for (var doc in snapshot.docs) {
        String chatRoomID = doc.reference.parent.parent!.id; // Get parent chat room ID
        if (chatRoomID.contains(uid)) {
          List<String> ids = chatRoomID.split("_");
          userIds.addAll(ids);
        }
      }

      userIds.remove(uid);

      if (userIds.isEmpty) return [];

      var userDocs = await _firestore
          .collection("Users")
          .where("uid", whereIn: userIds.toList())
          .get();

      return userDocs.docs.map((doc) => doc.data()).toList();
    });
  }

  void testFirestoreQuery() async {
    var snapshot = await _firestore.collection("chat_rooms").get();
    print("Chat Rooms Retrieved: ${snapshot.docs.length}");
    for (var doc in snapshot.docs) {
      print("Chat Room ID: ${doc.id}");
    }
  }

  static  formatMessage(messageData){
    if (messageData != null) {
      // Format the timestamp if it exists
      Timestamp? timestamp = messageData['timestamp'];
      String formattedDate = "";
      if (timestamp != null) {
        DateTime dateTime = timestamp.toDate();
        DateTime now = DateTime.now();
        int differenceInDays = DateTime(now.year, now.month, now.day)
            .difference(DateTime(dateTime.year, dateTime.month, dateTime.day))
            .inDays;

        if (differenceInDays == 0) {
          formattedDate = DateFormat('hh:mm a').format(dateTime);
        } else if (differenceInDays == 1) {
          formattedDate = "Yesterday";
        } else {
          formattedDate = DateFormat('MM/dd/yy').format(dateTime);
        }
      }
      return {
        'lastMessage': messageData['message'] ?? "New User",
        'formattedDate': formattedDate,
      };
    } else {
      return {
        'lastMessage': "New User",
        'formattedDate': "",
      };
    }
  }

  Future<Map<String, dynamic>?> getLastMessage(userID) async {
    final String currentID = _auth.currentUser!.uid;
    List<String> ids = [currentID, userID];
    ids.sort();
    String chatRoomID = ids.join("_");
    try {
      // Query the messages sub-collection, ordered by timestamp, limiting to 1 (latest message)
      QuerySnapshot querySnapshot = await _firestore
          .collection("chat_rooms")            // Access the chat_rooms collection
          .doc(chatRoomID)                     // Access the specific chat room document
          .collection("messages")              // Access the messages sub-collection
          .orderBy("timestamp", descending: true) // Order by timestamp (newest first)
          .limit(1)                            // Limit the result to 1 (latest message)
          .get();                              // Get the query snapshot

      if (querySnapshot.docs.isNotEmpty) {
        // Get the last message data (the first document in the ordered list)
        final lastMessage = querySnapshot.docs.first.data() as Map<String, dynamic>;
        return lastMessage;
      } else {
        // Handle the case where there are no messages
        //print("No messages found");
        return null;
      }
    } catch (e) {
      // Handle any errors that occur during the fetch
      //print("Error fetching last message: $e");
      return null;
    }
  }

  Future<void> sendMessage(String receiverID, message) async {
    final String currentID = _auth.currentUser!.uid;
    final String currentEmail = _auth.currentUser!.email!;
    final Timestamp timestamp = Timestamp.now();

    Message newMessage = Message(
      senderEmail: currentEmail,
      senderID: currentID,
      message: message,
      timestamp: timestamp,
      receiverID: receiverID,
    );

    List<String> ids = [currentID, receiverID];
    ids.sort();
    String chatRoomID = ids.join("_");

    await _firestore
        .collection("chat_rooms")
        .doc(chatRoomID)
        .collection("messages")
        .add(newMessage.toMap());
  }

  Stream<QuerySnapshot> getMessages(String userID, otherUserID) {
    List<String> ids = [userID, otherUserID];
    ids.sort();
    String chatRoomID = ids.join("_");

    return _firestore
        .collection("chat_rooms")
        .doc(chatRoomID)
        .collection("messages")
        .orderBy("timestamp", descending: false)
        .snapshots();
  }
}
