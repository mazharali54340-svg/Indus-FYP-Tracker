import 'package:cloud_firestore/cloud_firestore.dart';

// An FYP group. Stored in Firestore under groups/{id}.
class GroupInfo {
  final String id;
  final String name;
  final List<String> memberEmails;
  final String supervisorEmail;

  const GroupInfo({
    this.id = '',
    required this.name,
    required this.memberEmails,
    required this.supervisorEmail,
  });

  factory GroupInfo.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return GroupInfo(
      id: doc.id,
      name: (d['name'] ?? '') as String,
      memberEmails: List<String>.from(d['memberEmails'] ?? const []),
      supervisorEmail: (d['supervisorEmail'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'memberEmails': memberEmails,
        'supervisorEmail': supervisorEmail,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
