import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:job_portal/Riverpod/profileprovider.dart';
import 'package:job_portal/User_side/settings_page.dart';
import '../references/reference.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'edit_profile.dart';
import 'home_page.dart';
import 'resume_page.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  StreamSubscription<Map<String, dynamic>?>? _profileSub;
  StreamSubscription<User?>? _authSub;
  Map<String, dynamic>? _profileData;
  User? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _currentUser = FirebaseAuth.instance.currentUser;
    _listenAuthAndProfile();
  }

  void _listenAuthAndProfile() {
    _authSub = FirebaseAuth.instance.userChanges().listen((user) {
      if (!mounted) return;
      setState(() {
        _currentUser = user ?? FirebaseAuth.instance.currentUser;
      });
      _subscribeProfile(_currentUser?.uid);
    });

    final uid = _currentUser?.uid;
    if (uid != null && uid.isNotEmpty) {
      _subscribeProfile(uid);
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _subscribeProfile(String? uid) {
    _profileSub?.cancel();
    if (uid == null || uid.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    // Immediately fetch existing profile from Firestore for zero-latency display
    AuthService().getUserProfile(uid).then((data) {
      if (mounted && data != null) {
        setState(() {
          _profileData = data;
          _isLoading = false;
        });
        ref.read(profileProvider.notifier).loadFromFirestore(data);
      }
    }).catchError((_) {
      if (mounted) setState(() => _isLoading = false);
    });

    // Real-time live Firestore updates
    _profileSub = FirestoreService().streamUserProfile(uid).listen(
      (data) {
        if (!mounted) return;
        setState(() {
          if (data != null) {
            _profileData = data;
          }
          _isLoading = false;
        });
        if (data != null) {
          ref.read(profileProvider.notifier).loadFromFirestore(data);
        }
      },
      onError: (err) {
        if (mounted) setState(() => _isLoading = false);
      },
    );
  }

  void _openEditProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const EditProfilePage(),
      ),
    ).then((_) {
      if (_currentUser?.uid != null) {
        _subscribeProfile(_currentUser!.uid);
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }

  String _clean(dynamic val) => val?.toString().trim() ?? '';

  @override
  Widget build(BuildContext context) {
    final fallbackProfile = ref.watch(profileProvider);
    final data = _profileData;
    final authUser = _currentUser ?? FirebaseAuth.instance.currentUser;

    if (_isLoading && data == null && fallbackProfile.fullName.isEmpty) {
      return Scaffold(
        backgroundColor: backgroundColor,
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final docName = _clean(data?['fullName']).isNotEmpty
        ? _clean(data?['fullName'])
        : _clean(data?['name']);
    final fullName = docName.isNotEmpty
        ? docName
        : (_clean(fallbackProfile.fullName).isNotEmpty
            ? _clean(fallbackProfile.fullName)
            : (_clean(authUser?.displayName).isNotEmpty
                ? _clean(authUser?.displayName)
                : 'Job Seeker'));

    final docAbout = _clean(data?['aboutMe']).isNotEmpty
        ? _clean(data?['aboutMe'])
        : _clean(data?['bio']);
    final aboutMe = docAbout.isNotEmpty
        ? docAbout
        : (_clean(fallbackProfile.aboutMe).isNotEmpty
            ? _clean(fallbackProfile.aboutMe)
            : 'No bio added yet.');

    String fallbackRegDate = '';
    if (data?['createdAt'] != null) {
      try {
        final createdAt = data!['createdAt'];
        DateTime dt = createdAt is DateTime
            ? createdAt
            : (createdAt as dynamic).toDate();
        final day = dt.day.toString().padLeft(2, '0');
        final month = dt.month.toString().padLeft(2, '0');
        final year = dt.year.toString();
        fallbackRegDate = '$day-$month-$year';
      } catch (_) {}
    }
    if (fallbackRegDate.isEmpty && authUser?.metadata.creationTime != null) {
      final ct = authUser!.metadata.creationTime!;
      final day = ct.day.toString().padLeft(2, '0');
      final month = ct.month.toString().padLeft(2, '0');
      final year = ct.year.toString();
      fallbackRegDate = '$day-$month-$year';
    }

    final docEmail = _clean(data?['email']);
    final email = docEmail.isNotEmpty
        ? docEmail
        : (_clean(fallbackProfile.email).isNotEmpty
            ? _clean(fallbackProfile.email)
            : (_clean(authUser?.email).isNotEmpty
                ? _clean(authUser?.email)
                : 'Not specified'));

    final docPhone = _clean(data?['phone']).isNotEmpty
        ? _clean(data?['phone'])
        : (_clean(data?['mobile']).isNotEmpty
            ? _clean(data?['mobile'])
            : _clean(data?['phoneNumber']));
    final mobile = docPhone.isNotEmpty
        ? docPhone
        : (_clean(fallbackProfile.mobile).isNotEmpty
            ? _clean(fallbackProfile.mobile)
            : (_clean(authUser?.phoneNumber).isNotEmpty
                ? _clean(authUser?.phoneNumber)
                : 'Not specified'));

    final docLoc = _clean(data?['location']).isNotEmpty
        ? _clean(data?['location'])
        : (_clean(data?['city']).isNotEmpty
            ? _clean(data?['city'])
            : _clean(data?['address']));
    final location = docLoc.isNotEmpty
        ? docLoc
        : (_clean(fallbackProfile.location).isNotEmpty
            ? _clean(fallbackProfile.location)
            : 'Not specified');

    final docExp = _clean(data?['experience']).isNotEmpty
        ? _clean(data?['experience'])
        : (_clean(data?['totalExperience']).isNotEmpty
            ? _clean(data?['totalExperience'])
            : _clean(data?['exp']));
    final experience = docExp.isNotEmpty
        ? docExp
        : (_clean(fallbackProfile.experience).isNotEmpty
            ? _clean(fallbackProfile.experience)
            : 'Not specified');

    final docEdu = _clean(data?['education']).isNotEmpty
        ? _clean(data?['education'])
        : (_clean(data?['degree']).isNotEmpty
            ? _clean(data?['degree'])
            : _clean(data?['qualification']));
    final education = docEdu.isNotEmpty
        ? docEdu
        : (_clean(fallbackProfile.education).isNotEmpty
            ? _clean(fallbackProfile.education)
            : 'Not specified');

    final docDob = _clean(data?['dateOfBirth']).isNotEmpty
        ? _clean(data?['dateOfBirth'])
        : (_clean(data?['dob']).isNotEmpty
            ? _clean(data?['dob'])
            : _clean(data?['birthDate']));
    final dateOfBirth = docDob.isNotEmpty
        ? docDob
        : (_clean(fallbackProfile.dateOfBirth).isNotEmpty
            ? _clean(fallbackProfile.dateOfBirth)
            : 'Not specified');

    final docGender = _clean(data?['gender']).isNotEmpty
        ? _clean(data?['gender'])
        : _clean(data?['sex']);
    final gender = docGender.isNotEmpty
        ? docGender
        : (_clean(fallbackProfile.gender).isNotEmpty
            ? _clean(fallbackProfile.gender)
            : 'Not specified');

    final docDate = _clean(data?['registrationDate']).isNotEmpty
        ? _clean(data?['registrationDate'])
        : _clean(data?['date']);
    final registrationDate = docDate.isNotEmpty
        ? docDate
        : (_clean(fallbackProfile.registrationDate).isNotEmpty
            ? _clean(fallbackProfile.registrationDate)
            : (fallbackRegDate.isNotEmpty
                ? fallbackRegDate
                : 'Recent'));

    List<String> skills = [];
    if (data?['technicalSkills'] is List) {
      skills = List<String>.from((data!['technicalSkills'] as List)
          .map((e) => _clean(e))
          .where((s) => s.isNotEmpty));
    } else if (data?['skills'] is List) {
      skills = List<String>.from((data!['skills'] as List)
          .map((e) => _clean(e))
          .where((s) => s.isNotEmpty));
    } else if (_clean(data?['technicalSkills']).isNotEmpty) {
      skills = _clean(data?['technicalSkills'])
          .split(',')
          .map((e) => e.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } else if (fallbackProfile.technicalSkills.isNotEmpty) {
      skills = fallbackProfile.technicalSkills;
    }

    String initials = "U";
    if (fullName.isNotEmpty && fullName != 'Job Seeker') {
      final parts = fullName.split(RegExp(r'\s+'));
      if (parts.length >= 2 &&
          parts[0].isNotEmpty &&
          parts[1].isNotEmpty) {
        initials = "${parts[0][0]}${parts[1][0]}".toUpperCase();
      } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
        initials = parts[0][0].toUpperCase();
      }
    } else if (email.isNotEmpty && email != 'Not specified') {
      initials = email[0].toUpperCase();
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        top: true,
        bottom: false,
        child: Column(
          children: [
            Container(
              height: 58,
              width: double.infinity,
              decoration: BoxDecoration(
                color: backgroundColor,
                border: const Border(
                  bottom: BorderSide(
                    color: Color(0xFFE3E3E3),
                    width: 1,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        } else {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const HomePage()),
                            (route) => false,
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          size: 18,
                          color: textColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      "My Profile",
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: fontweight,
                        color: navyColor,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const SettingsPage()),
                        );
                      },
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Color(0xFF3D687A),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(Icons.settings,
                              color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 13, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: borderColor,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 75,
                              height: 75,
                              decoration: BoxDecoration(
                                color: avatarColor,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                initials,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              fullName,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              aboutMe,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: greyColor,
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: 110,
                              height: 34,
                              child: ElevatedButton(
                                onPressed: _openEditProfile,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: blueColor,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                child: const Text(
                                  "Edit Profile",
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: Color(0xFFE6E6E6),
                            ),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Profile Information",
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            ProfileDetail(
                              title: "Email Address",
                              value: email,
                              onTap: _openEditProfile,
                            ),
                            const SizedBox(height: 10),
                            ProfileDetail(
                              title: "Phone Number",
                              value: mobile,
                              onTap: _openEditProfile,
                            ),
                            const SizedBox(height: 10),
                            ProfileDetail(
                              title: "Location",
                              value: location,
                              onTap: _openEditProfile,
                            ),
                            const SizedBox(height: 10),
                            ProfileDetail(
                              title: "Total Experience",
                              value: experience,
                              onTap: _openEditProfile,
                            ),
                            const SizedBox(height: 10),
                            ProfileDetail(
                              title: "Education",
                              value: education,
                              onTap: _openEditProfile,
                            ),
                            const SizedBox(height: 10),
                            ProfileDetail(
                              title: "Date of Birth",
                              value: dateOfBirth,
                              onTap: _openEditProfile,
                            ),
                            const SizedBox(height: 10),
                            ProfileDetail(
                              title: "Gender",
                              value: gender,
                              onTap: _openEditProfile,
                            ),
                            const SizedBox(height: 10),
                            ProfileDetail(
                              title: "Registration Date",
                              value: registrationDate,
                              onTap: _openEditProfile,
                            ),
                            const SizedBox(height: 16),
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: Color(0xFFE6E6E6),
                            ),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Technical Skills",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: skills.isNotEmpty
                                  ? Wrap(
                                      spacing: 6,
                                      runSpacing: 8,
                                      children: skills
                                          .map((s) => SkillChip(text: s))
                                          .toList(),
                                    )
                                  : Text(
                                      "No technical skills added yet. Tap 'Edit Profile' to add.",
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: greyColor,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "My Resume",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ResumePage(),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: borderColor,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0F5FF),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.picture_as_pdf_outlined,
                                  color: Color(0xFF2864E8),
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "My Resume",
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: textColor,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      "View and manage your resume",
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: greyColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 15,
                                color: Color(0xFF737B87),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileDetail extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback? onTap;

  const ProfileDetail({
    super.key,
    required this.title,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isNotSpecified = value.trim().isEmpty || value == 'Not specified';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: SizedBox(
          width: double.infinity,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF7A818C),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isNotSpecified ? 'Not specified' : value,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isNotSpecified ? FontWeight.w400 : FontWeight.w500,
                        color: isNotSpecified
                            ? const Color(0xFF9AA2AF)
                            : const Color(0xFF17233B),
                        fontStyle:
                            isNotSpecified ? FontStyle.italic : FontStyle.normal,
                      ),
                    ),
                  ],
                ),
              ),
              if (isNotSpecified && onTap != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Add",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: blueColor,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.add_circle_outline,
                        size: 14,
                        color: blueColor,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class SkillChip extends StatelessWidget {
  final String text;

  const SkillChip({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F5FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: blueColor,
        ),
      ),
    );
  }
}
