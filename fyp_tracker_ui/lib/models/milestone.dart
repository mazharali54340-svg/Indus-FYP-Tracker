enum MilestoneStatus { todo, inProgress, done }

enum ReviewStatus { pending, approved, rejected }

enum DueStatus { upcoming, dueSoon, overdue, completed }

// One milestone of an FYP group (UI-only model; saved in memory for now).
class Milestone {
  String title;
  DateTime dueDate;
  MilestoneStatus status;
  String? proofName;
  String comment;
  ReviewStatus review;

  Milestone({
    required this.title,
    required this.dueDate,
    this.status = MilestoneStatus.todo,
    this.proofName,
    this.comment = '',
    this.review = ReviewStatus.pending,
  });

  // Upcoming / Due Soon (within 3 days) / Overdue, as in the Assignment 1 wireframe.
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
