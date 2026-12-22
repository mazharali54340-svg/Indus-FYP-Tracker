import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/group.dart';
import '../models/milestone.dart';

// All reading and writing of groups and milestones (Cloud Firestore).
//   groups/{groupId}                        name, memberEmails, supervisorEmail
//   groups/{groupId}/milestones/{id}        title, dueDate, status, proofLink, comment, review
class DbService {
  static const _wait = Duration(seconds: 15);

  static FirebaseFirestore get _db => FirebaseFirestore.instance;
  static CollectionReference<Map<String, dynamic>> get _groups => _db.collection('groups');
  static CollectionReference<Map<String, dynamic>> _milestones(String groupId) =>
      _groups.doc(groupId).collection('milestones');

  // ---- groups ----
  static Stream<List<GroupInfo>> studentGroups(String email) => _groups
      .where('memberEmails', arrayContains: email)
      .snapshots()
      .map((s) => s.docs.map(GroupInfo.fromDoc).toList());

  static Stream<List<GroupInfo>> supervisorGroups(String email) => _groups
      .where('supervisorEmail', isEqualTo: email)
      .snapshots()
      .map((s) => s.docs.map(GroupInfo.fromDoc).toList());

  static Future<void> createGroup(GroupInfo g) async {
    await _groups.add(g.toMap()).timeout(_wait);
  }

  // ---- milestones ----
  static Stream<List<Milestone>> milestones(String groupId) => _milestones(groupId)
      .orderBy('dueDate')
      .snapshots()
      .map((s) => s.docs.map(Milestone.fromDoc).toList());

  // Creates the milestone when it has no id yet, otherwise updates it.
  static Future<void> saveMilestone(
    String groupId,
    Milestone m, {
    bool submitForReview = false,
  }) async {
    final col = _milestones(groupId);
    if (m.id.isEmpty) {
      await col.add(m.toMap()).timeout(_wait);
      return;
    }
    final data = <String, dynamic>{
      'title': m.title,
      'dueDate': Timestamp.fromDate(m.dueDate),
      'status': m.status.name,
      'proofLink': m.proofLink,
    };
    if (submitForReview) data['review'] = ReviewStatus.pending.name;
    await col.doc(m.id).update(data).timeout(_wait);
  }

  static Future<void> deleteMilestone(String groupId, String id) async {
    await _milestones(groupId).doc(id).delete().timeout(_wait);
  }

  // Supervisor decision.
  static Future<void> review(
    String groupId,
    String id,
    ReviewStatus result,
    String comment,
  ) async {
    await _milestones(groupId)
        .doc(id)
        .update({'review': result.name, 'comment': comment})
        .timeout(_wait);
  }
}
