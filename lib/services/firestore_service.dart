import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream active jobs
  Stream<List<Map<String, dynamic>>> streamActiveJobs() {
    return _firestore
        .collection('jobs')
        .where('status', isEqualTo: 'Active')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return data;
            }).toList());
  }

  // Stream all jobs for admin
  Stream<List<Map<String, dynamic>>> streamAllJobs() {
    return _firestore
        .collection('jobs')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return data;
            }).toList())
        .handleError((error) {
          return <Map<String, dynamic>>[];
        });
  }

  // Stream user applications
  Stream<List<Map<String, dynamic>>> streamUserApplications(String userId) {
    return _firestore
        .collection('applications')
        .where('applicantId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return data;
            }).toList())
        .handleError((error) {
          return <Map<String, dynamic>>[];
        });
  }

  // Stream all applications for admin
  Stream<List<Map<String, dynamic>>> streamAllApplications() {
    return _firestore
        .collection('applications')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return data;
            }).toList())
        .handleError((error) {
          return <Map<String, dynamic>>[];
        });
  }

  // Stream employer jobs
  Stream<List<Map<String, dynamic>>> streamEmployerJobs(String employerId) {
    return _firestore
        .collection('jobs')
        .where('employerId', isEqualTo: employerId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return data;
            }).toList())
        .handleError((error) {
          return <Map<String, dynamic>>[];
        });
  }

  // Stream categories
  Stream<List<Map<String, dynamic>>> streamCategories() {
    return _firestore
        .collection('categories')
        .where('status', isEqualTo: 'Active')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return data;
            }).toList());
  }

  // Post a new job
  Future<DocumentReference<Map<String, dynamic>>> postJob(Map<String, dynamic> jobData) async {
    final now = FieldValue.serverTimestamp();
    jobData['createdAt'] = now;
    jobData['updatedAt'] = now;
    return await _firestore.collection('jobs').add(jobData);
  }

  // Apply for a job
  Future<DocumentReference<Map<String, dynamic>>> submitApplication(Map<String, dynamic> appData) async {
    final now = FieldValue.serverTimestamp();
    appData['createdAt'] = now;
    appData['updatedAt'] = now;
    return await _firestore.collection('applications').add(appData);
  }

  // Stream single user / employee profile
  Stream<Map<String, dynamic>?> streamUserProfile(String uid) {
    if (uid.isEmpty) return Stream.value(null);
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .asyncMap((doc) async {
      if (doc.exists && doc.data() != null && doc.data()!.isNotEmpty) {
        return doc.data();
      }
      try {
        final empDoc = await _firestore.collection('employees').doc(uid).get();
        if (empDoc.exists && empDoc.data() != null) {
          return empDoc.data();
        }
      } catch (_) {}
      return doc.data();
    }).handleError((error) {
      return null;
    });
  }

  // Update user profile
  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    final now = FieldValue.serverTimestamp();
    data['updatedAt'] = now;
    data['uid'] = uid;

    final docRef = _firestore.collection('users').doc(uid);
    try {
      final docSnap = await docRef.get();
      if (!docSnap.exists) {
        data['createdAt'] = now;
        if (!data.containsKey('role') || data['role'] == null) {
          data['role'] = 'user';
        }
        if (!data.containsKey('status') || data['status'] == null) {
          data['status'] = 'Active';
        }
      } else {
        final existing = docSnap.data();
        if (existing != null) {
          if (!data.containsKey('role') || data['role'] == null) {
            data['role'] = existing['role'] ?? 'user';
          }
          if (!data.containsKey('status') || data['status'] == null) {
            data['status'] = existing['status'] ?? 'Active';
          }
          if (!data.containsKey('createdAt') && existing['createdAt'] == null) {
            data['createdAt'] = now;
          }
          if ((!data.containsKey('fullName') || data['fullName'] == null || data['fullName'].toString().trim().isEmpty) &&
              existing['fullName'] == null &&
              existing['name'] != null) {
            data['fullName'] = existing['name'];
          }
        }
      }
    } catch (_) {}

    await docRef.set(data, SetOptions(merge: true));
    try {
      await _firestore.collection('employees').doc(uid).set(data, SetOptions(merge: true));
    } catch (_) {}
  }

  // Stream all users for admin
  Stream<List<Map<String, dynamic>>> streamAllUsers() {
    return _firestore.collection('users').snapshots().map((snapshot) => snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        }).toList()).handleError((error) {
          return <Map<String, dynamic>>[];
        });
  }

  // Stream job seekers for admin
  Stream<List<Map<String, dynamic>>> streamJobSeekers() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs
          .where((doc) {
            final role = (doc.data()['role'] ?? 'user').toString().toLowerCase();
            return role == 'user' || role == 'job_seeker' || role == 'jobseeker';
          })
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          })
          .toList();
    }).handleError((error) {
      return <Map<String, dynamic>>[];
    });
  }

  // Stream all employers / employees for admin
  Stream<List<Map<String, dynamic>>> streamEmployers() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs
          .where((doc) {
            final data = doc.data();
            final role = (data['role'] ?? '').toString().toLowerCase();
            final hasCompany = data['companyName'] != null && data['companyName'].toString().trim().isNotEmpty;
            return role == 'employer' || role == 'employee' || hasCompany;
          })
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          })
          .toList();
    }).handleError((error) {
      return <Map<String, dynamic>>[];
    });
  }

  // Stream applications for an employer's jobs
  Stream<List<Map<String, dynamic>>> streamEmployerApplications(String employerId) {
    return _firestore
        .collection('applications')
        .where('employerId', isEqualTo: employerId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return data;
            }).toList());
  }

  // Update application status
  Future<void> updateApplicationStatus(String applicationId, String status) async {
    await _firestore.collection('applications').doc(applicationId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
