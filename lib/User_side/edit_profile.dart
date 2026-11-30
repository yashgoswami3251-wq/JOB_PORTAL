import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:job_portal/Riverpod/profileprovider.dart';
import 'package:job_portal/User_side/forgot_password.dart';

import '../references/reference.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'home_page.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController mobileController;
  late TextEditingController locationController;
  late TextEditingController experienceController;
  late TextEditingController educationController;
  late TextEditingController dobController;
  late TextEditingController skillsController;
  late TextEditingController dateController;
  late TextEditingController aboutController;
  String selectedGender = 'Male';
  final List<String> genders = ['Male', 'Female', 'Other'];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    final profile = ref.read(profileProvider);

    nameController = TextEditingController(text: profile.fullName);
    emailController = TextEditingController(text: profile.email);
    mobileController = TextEditingController(text: profile.mobile);
    locationController = TextEditingController(text: profile.location);
    experienceController = TextEditingController(text: profile.experience);
    educationController = TextEditingController(text: profile.education);
    dobController = TextEditingController(text: profile.dateOfBirth);
    skillsController =
        TextEditingController(text: profile.technicalSkills.join(', '));
    if (profile.gender.isNotEmpty && genders.contains(profile.gender)) {
      selectedGender = profile.gender;
    }
    dateController = TextEditingController(text: profile.registrationDate);
    aboutController = TextEditingController(text: profile.aboutMe);

    _loadExistingProfile();
  }

  Future<void> _loadExistingProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      if (emailController.text.trim().isEmpty && user.email != null) {
        emailController.text = user.email!;
      }
      final data = await AuthService().getUserProfile(user.uid);
      if (data != null && mounted) {
        setState(() {
          if (nameController.text.trim().isEmpty) {
            nameController.text =
                (data['fullName'] ?? data['name'] ?? user.displayName ?? '')
                    .toString();
          }
          if (emailController.text.trim().isEmpty) {
            emailController.text = (data['email'] ?? user.email ?? '').toString();
          }
          if (mobileController.text.trim().isEmpty) {
            mobileController.text = (data['phone'] ??
                    data['mobile'] ??
                    data['phoneNumber'] ??
                    user.phoneNumber ??
                    '')
                .toString();
          }
          if (locationController.text.trim().isEmpty) {
            locationController.text =
                (data['location'] ?? data['city'] ?? data['address'] ?? '')
                    .toString();
          }
          if (experienceController.text.trim().isEmpty) {
            final exp = data['experience'] ??
                data['totalExperience'] ??
                data['exp'];
            if (exp != null) experienceController.text = exp.toString();
          }
          if (educationController.text.trim().isEmpty) {
            final edu = data['education'] ??
                data['degree'] ??
                data['qualification'];
            if (edu != null) educationController.text = edu.toString();
          }
          if (dobController.text.trim().isEmpty) {
            final dob = data['dateOfBirth'] ?? data['dob'] ?? data['birthDate'];
            if (dob != null) dobController.text = dob.toString();
          }
          if (data['gender'] != null &&
              genders.contains(data['gender'].toString())) {
            selectedGender = data['gender'].toString();
          } else if (data['sex'] != null &&
              genders.contains(data['sex'].toString())) {
            selectedGender = data['sex'].toString();
          }
          if (skillsController.text.trim().isEmpty) {
            if (data['technicalSkills'] is List) {
              skillsController.text =
                  (data['technicalSkills'] as List).join(', ');
            } else if (data['skills'] is List) {
              skillsController.text = (data['skills'] as List).join(', ');
            } else if (data['technicalSkills'] != null) {
              skillsController.text = data['technicalSkills'].toString();
            } else if (data['skills'] != null) {
              skillsController.text = data['skills'].toString();
            }
          }
          if (dateController.text.trim().isEmpty) {
            String regDate =
                (data['registrationDate'] ?? data['date'] ?? '').toString();
            if (regDate.isEmpty && data['createdAt'] != null) {
              try {
                final createdAt = data['createdAt'];
                DateTime dt = createdAt is DateTime
                    ? createdAt
                    : (createdAt as dynamic).toDate();
                final day = dt.day.toString().padLeft(2, '0');
                final month = dt.month.toString().padLeft(2, '0');
                final year = dt.year.toString();
                regDate = '$day-$month-$year';
              } catch (_) {}
            }
            if (regDate.isEmpty && user.metadata.creationTime != null) {
              final ct = user.metadata.creationTime!;
              final day = ct.day.toString().padLeft(2, '0');
              final month = ct.month.toString().padLeft(2, '0');
              final year = ct.year.toString();
              regDate = '$day-$month-$year';
            }
            dateController.text = regDate;
          }
          if (aboutController.text.trim().isEmpty) {
            aboutController.text =
                (data['aboutMe'] ?? data['bio'] ?? '').toString();
          }
        });
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    mobileController.dispose();
    locationController.dispose();
    experienceController.dispose();
    educationController.dispose();
    dobController.dispose();
    skillsController.dispose();
    dateController.dispose();
    aboutController.dispose();
    super.dispose();
  }

  Future<void> _selectDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        final day = picked.day.toString().padLeft(2, '0');
        final month = picked.month.toString().padLeft(2, '0');
        final year = picked.year.toString();
        dobController.text = '$day-$month-$year';
      });
    }
  }

  Future<void> _selectRegistrationDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        final day = picked.day.toString().padLeft(2, '0');
        final month = picked.month.toString().padLeft(2, '0');
        final year = picked.year.toString();
        dateController.text = '$day-$month-$year';
      });
    }
  }

  Future<void> saveChanges() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = mobileController.text.trim();
    final location = locationController.text.trim();
    final exp = experienceController.text.trim();
    final edu = educationController.text.trim();
    final dob = dobController.text.trim();
    final gender = selectedGender;
    final skillsList = skillsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final regDate = dateController.text.trim();
    final about = aboutController.text.trim();

    final currentProfile = ref.read(profileProvider);
    final currentUser = FirebaseAuth.instance.currentUser;
    final userEmail = email.isNotEmpty
        ? email
        : ((currentUser?.email != null && currentUser!.email!.isNotEmpty)
            ? currentUser.email!
            : currentProfile.email.trim());

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your full name")),
      );
      return;
    }

    if (userEmail.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your email address")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      ref.read(profileProvider.notifier).loadFromFirestore({
        'fullName': name,
        'email': userEmail,
        'phone': phone,
        'mobile': phone,
        'location': location,
        'experience': exp,
        'education': edu,
        'dateOfBirth': dob,
        'gender': gender,
        'technicalSkills': skillsList,
        'skills': skillsList,
        'registrationDate': regDate,
        'date': regDate,
        'aboutMe': about,
        'bio': about,
        'resume': currentProfile.resume,
      });

      if (currentUser != null) {
        if (name.isNotEmpty && currentUser.displayName != name) {
          try {
            await currentUser.updateDisplayName(name);
          } catch (_) {}
        }

        await FirestoreService().updateUserProfile(currentUser.uid, {
          'fullName': name,
          'email': userEmail,
          'mobile': phone,
          'phone': phone,
          'location': location,
          'experience': exp,
          'education': edu,
          'dateOfBirth': dob,
          'gender': gender,
          'technicalSkills': skillsList,
          'skills': skillsList,
          'registrationDate': regDate,
          'aboutMe': about,
          'bio': about,
        });
      }

      if (!mounted) return;
      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile updated successfully"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to update profile: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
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
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(
                      Icons.arrow_back,
                      size: 24,
                      color: textColor,
                    ),
                  ),
                  Text(
                    "Edit Profile",
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: fontweight,
                      color: textColor,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomePage(),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Icon(
                        Icons.home_outlined,
                        color: textColor,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: borderColor,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Stack(
                            children: [
                              Container(
                                width: 75,
                                height: 75,
                                decoration: BoxDecoration(
                                  color: avatarColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Builder(
                                    builder: (context) {
                                      final name = nameController.text.trim();
                                      String initials = "U";
                                      if (name.isNotEmpty) {
                                        final parts = name.split(RegExp(r'\s+'));
                                        if (parts.length >= 2 &&
                                            parts[0].isNotEmpty &&
                                            parts[1].isNotEmpty) {
                                          initials =
                                              "${parts[0][0]}${parts[1][0]}"
                                                  .toUpperCase();
                                        } else if (parts.isNotEmpty &&
                                            parts[0].isNotEmpty) {
                                          initials = parts[0][0].toUpperCase();
                                        }
                                      }
                                      return Text(
                                        initials,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 23,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: blueColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        const FormLabel(text: "Full Name"),
                        const SizedBox(height: 6),
                        ProfileTextField(
                          controller: nameController,
                        ),
                        const SizedBox(height: 15),
                        const FormLabel(text: "Email Address"),
                        const SizedBox(height: 6),
                        ProfileTextField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 15),
                        const FormLabel(text: "Phone Number"),
                        const SizedBox(height: 6),
                        ProfileTextField(
                          controller: mobileController,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 15),
                        const FormLabel(text: "Location"),
                        const SizedBox(height: 6),
                        ProfileTextField(
                          controller: locationController,
                        ),
                        const SizedBox(height: 15),
                        const FormLabel(text: "Total Experience"),
                        const SizedBox(height: 6),
                        ProfileTextField(
                          controller: experienceController,
                          hintText: "e.g. 2 Years, Fresher",
                        ),
                        const SizedBox(height: 15),
                        const FormLabel(text: "Education"),
                        const SizedBox(height: 6),
                        ProfileTextField(
                          controller: educationController,
                          hintText: "e.g. B.Tech in Computer Science",
                        ),
                        const SizedBox(height: 15),
                        const FormLabel(text: "Date of Birth"),
                        const SizedBox(height: 6),
                        ProfileTextField(
                          controller: dobController,
                          readOnly: true,
                          hintText: "DD-MM-YYYY",
                          suffixIcon: IconButton(
                            onPressed: _selectDob,
                            icon: const Icon(
                              Icons.calendar_month,
                              size: 20,
                              color: Color(0xFF697383),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        const FormLabel(text: "Gender"),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 11),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(color: const Color(0xFFE1E5E9)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedGender,
                              isExpanded: true,
                              icon: const Icon(Icons.arrow_drop_down,
                                  color: Color(0xFF697383)),
                              items: genders.map((g) {
                                return DropdownMenuItem<String>(
                                  value: g,
                                  child: Text(
                                    g,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF17233B),
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => selectedGender = val);
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        const FormLabel(
                            text: "Technical Skills (comma separated)"),
                        const SizedBox(height: 6),
                        ProfileTextField(
                          controller: skillsController,
                          hintText: "Flutter, Dart, Firebase, Python",
                        ),
                        const SizedBox(height: 15),
                        const FormLabel(text: "Registration Date"),
                        const SizedBox(height: 6),
                        ProfileTextField(
                          controller: dateController,
                          readOnly: true,
                          suffixIcon: IconButton(
                            onPressed: _selectRegistrationDate,
                            icon: const Icon(
                              Icons.calendar_month,
                              size: 20,
                              color: Color(0xFF697383),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        const FormLabel(text: "Personal Information / Bio"),
                        const SizedBox(height: 6),
                        ProfileTextField(
                          controller: aboutController,
                          maxLines: 3,
                          hintText: "Tell us something about yourself...",
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 42,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : saveChanges,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: blueColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    "Save Changes",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ChangePasswordPage(),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              "Change Password",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: blueColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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

class FormLabel extends StatelessWidget {
  final String text;

  const FormLabel({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: Color(0xFF687384),
      ),
    );
  }
}

class ProfileTextField extends StatelessWidget {
  final TextEditingController controller;
  final bool readOnly;
  final Widget? suffixIcon;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? hintText;

  const ProfileTextField({
    super.key,
    required this.controller,
    this.readOnly = false,
    this.suffixIcon,
    this.maxLines = 1,
    this.keyboardType,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontSize: 13,
        color: Color(0xFF17233B),
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: 13,
          color: greyColor,
        ),
        suffixIcon: suffixIcon,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 11,
          vertical: 10,
        ),
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: const BorderSide(
            color: Color(0xFFE1E5E9),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: const BorderSide(
            color: Color(0xFFE1E5E9),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: const BorderSide(
            color: Color(0xFF2864E8),
          ),
        ),
      ),
    );
  }
}
