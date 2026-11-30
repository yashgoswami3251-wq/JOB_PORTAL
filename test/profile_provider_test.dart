import 'package:flutter_test/flutter_test.dart';
import 'package:job_portal/Riverpod/profileprovider.dart';

void main() {
  group('UserProfile and ProfileNotifier', () {
    test('loadFromFirestore loads new registration fields correctly', () {
      final notifier = ProfileNotifier();
      final firestoreData = {
        'fullName': 'John Doe',
        'email': 'john@example.com',
        'phone': '9876543210',
        'location': 'New York',
        'registrationDate': '29-11-2026',
        'experience': '3 Years',
        'education': 'B.Tech in Computer Science',
        'dateOfBirth': '15-08-1998',
        'gender': 'Male',
        'technicalSkills': ['Flutter', 'Dart', 'Firebase'],
        'bio': 'Passionate mobile developer',
      };

      notifier.loadFromFirestore(firestoreData);

      final state = notifier.state;
      expect(state.fullName, 'John Doe');
      expect(state.email, 'john@example.com');
      expect(state.mobile, '9876543210');
      expect(state.location, 'New York');
      expect(state.registrationDate, '29-11-2026');
      expect(state.experience, '3 Years');
      expect(state.education, 'B.Tech in Computer Science');
      expect(state.dateOfBirth, '15-08-1998');
      expect(state.gender, 'Male');
      expect(state.technicalSkills, ['Flutter', 'Dart', 'Firebase']);
      expect(state.aboutMe, 'Passionate mobile developer');
    });

    test('loadFromFirestore handles comma-separated technical skills string', () {
      final notifier = ProfileNotifier();
      final firestoreData = {
        'fullName': 'Jane Doe',
        'experience': 'Fresher',
        'education': 'MCA',
        'dateOfBirth': '20-01-2001',
        'gender': 'Female',
        'technicalSkills': 'Flutter, Dart, Git, REST API',
      };

      notifier.loadFromFirestore(firestoreData);

      final state = notifier.state;
      expect(state.experience, 'Fresher');
      expect(state.education, 'MCA');
      expect(state.dateOfBirth, '20-01-2001');
      expect(state.gender, 'Female');
      expect(state.technicalSkills, ['Flutter', 'Dart', 'Git', 'REST API']);
    });
  });
}
