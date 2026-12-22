import 'package:cloud_firestore/cloud_firestore.dart';

enum MilestoneStatus { todo, inProgress, done }

enum ReviewStatus { pending, approved, rejected }

enum DueStatus { upcoming, dueSoon, overdue, completed }

// One milestone of an FYP group. Stored in Firestore under groups/{id}/milestones.
class Milestone {
  String id;
  String title;
  DateTime dueDate;
  MilestoneStatus status;
  String? proofLink;
  String comment;
  ReviewStatus review;

  Milestone({
    this.id = '',
    required this.title,
    required this.dueDate,
    this.status = MilestoneStatus.todo,
    this.proofLink,
    this.comment = '',
    this.review = ReviewStatus.pending,
  });

  factory Milestone.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    final ts = d['dueDate'];
    return Milestone(
      id: doc.id,
      title: (d['title'] ?? '') as String,
      dueDate: ts is Timestamp ? ts.toDate() : DateTime.now(),
      status: MilestoneStatus.values.firstWhere(
        (e) => e.name == d['status'],
        orElse: () => MilestoneStatus.todo,
      ),
      proofLink: d['proofLink'] as String?,
      comment: (d['comment'] ?? '') as String,
      review: ReviewStatus.values.firstWhere(
        (e) => e.name == d['review'],
        orElse: () => ReviewStatus.pending,
      ),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'dueDate': Timestamp.fromDate(dueDate),
        'status': status.name,
        'proofLink': proofLink,
        'comment': comment,
        'review': review.name,
      };

  // Upcoming / Due Soon (within 3 days) / Overdue.
  DueStatus get dueStatus {
    if (status == MilestoneStatus.done) return DueStatus.completed;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final days = due.difference(today).inDays;
    if (days < 0) return DueStatus.overdue;
    if (days <= 3) return DueStatus.dueSoon;
    return DueStatus.upcoming;
  }
}
