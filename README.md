# Indus FYP Tracker - Assignment 3 (Firebase)

Mobile Application Development | Mazhar Ali (162-2022)

Assignment 2 screens now read and write real data:
- Firebase Authentication: register / login (email + password), role saved per user
- Cloud Firestore: groups, milestones (add, update, delete, review), live updates

Not used: Firebase Storage (needs a paid billing plan). The proof is a link (Drive, GitHub, etc.).

## Setup (once)
1. Create a Firebase project, enable Email/Password sign-in and Firestore, paste the rules from `firestore.rules`.
2. Add an Android app with package name `com.example.fyp_tracker_ui`, download `google-services.json`.
3. Open `lib/firebase_options.dart` and paste 4 values from that JSON file.
4. Terminal in this folder:
   flutter pub get
   flutter run -d <your phone id>

## Test accounts used for the screenshots
- Student: mazhar@indus.edu.pk / 123456
- Supervisor: ameer@indus.edu.pk / 123456

## Tests
flutter test   (9 tests, no internet needed)


## Assignment 4 changes
- GENERATE PDF now builds a real PDF progress report (pdf + printing packages): preview, print, save.
- SHARE PDF opens the Android share sheet.
- Student Home shows all groups of the student (not only the first).
- firestore.rules: groups and milestones can be read only by the members and the supervisor of the group (old rules saved in firestore.rules.a3_backup).
- 2 new automated tests for the PDF report (11 in total).
