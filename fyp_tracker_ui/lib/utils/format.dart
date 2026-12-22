import '../models/milestone.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';

String statusLabel(MilestoneStatus s) {
  switch (s) {
    case MilestoneStatus.todo:
      return 'To Do';
    case MilestoneStatus.inProgress:
      return 'In Progress';
    case MilestoneStatus.done:
      return 'Done';
  }
}

String reviewLabel(ReviewStatus r) {
  switch (r) {
    case ReviewStatus.pending:
      return 'Pending';
    case ReviewStatus.approved:
      return 'Approved';
    case ReviewStatus.rejected:
      return 'Rejected';
  }
}
