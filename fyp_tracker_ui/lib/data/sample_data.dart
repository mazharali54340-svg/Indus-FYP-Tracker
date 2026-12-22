import '../models/group.dart';
import '../models/milestone.dart';

DateTime _daysFromNow(int d) => DateTime.now().add(Duration(days: d));

// Sample data so every screen has something to show. Replaced by Firestore in Assignment 3.
final List<Milestone> sampleMilestones = [
  Milestone(
    title: 'Requirement analysis',
    dueDate: _daysFromNow(-10),
    status: MilestoneStatus.done,
    proofName: 'srs_v1.pdf',
    review: ReviewStatus.approved,
    comment: 'Requirements are clear. Approved.',
  ),
  Milestone(
    title: 'System design',
    dueDate: _daysFromNow(-5),
    status: MilestoneStatus.done,
    proofName: 'design_v1.pdf',
    review: ReviewStatus.approved,
    comment: 'Good diagrams.',
  ),
  Milestone(
    title: 'UI design',
    dueDate: _daysFromNow(-2),
    status: MilestoneStatus.inProgress,
    proofName: 'screens_v1.pdf',
  ),
  Milestone(
    title: 'Database schema',
    dueDate: _daysFromNow(2),
    status: MilestoneStatus.inProgress,
  ),
  Milestone(
    title: 'Firebase setup',
    dueDate: _daysFromNow(20),
  ),
  Milestone(
    title: 'Proof upload',
    dueDate: _daysFromNow(30),
  ),
];

const List<GroupInfo> sampleSupervisorGroups = [
  GroupInfo(
    name: 'Indus FYP Tracker',
    memberEmails: ['mazhar@indus.edu.pk', 'jameel@indus.edu.pk', 'hassan@indus.edu.pk'],
    supervisorEmail: 'supervisor@indus.edu.pk',
  ),
  GroupInfo(
    name: 'Smart Campus Navigator',
    memberEmails: ['student1@indus.edu.pk', 'student2@indus.edu.pk'],
    supervisorEmail: 'supervisor@indus.edu.pk',
  ),
];
