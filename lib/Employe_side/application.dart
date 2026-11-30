import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:job_portal/Employe_side/profile.dart';

import '../references/reference.dart';
import '../services/firestore_service.dart';
import 'homepage.dart';


class Applicant {
  final String id;
  String name;
  String initials;
  String appliedDate;
  String experience;
  String skills;
  String status;
  String email;
  String phone;
  String currentCompany;
  String position;
  List<String> skillList;
  String coverLetter;

  Applicant({
    required this.id,
    required this.name,
    required this.initials,
    required this.appliedDate,
    required this.experience,
    required this.skills,
    required this.status,
    required this.email,
    required this.phone,
    required this.currentCompany,
    required this.position,
    required this.skillList,
    required this.coverLetter,
  });
}

class ApplicationPage extends StatefulWidget {
  const ApplicationPage({super.key});

  @override
  State<ApplicationPage> createState() => _ApplicationPageState();
}

class _ApplicationPageState extends State<ApplicationPage> {
  String selectedFilter = "All";
  final TextEditingController _searchController = TextEditingController();
  StreamSubscription<User?>? _authSub;
  StreamSubscription<List<Map<String, dynamic>>>? _sub;
  List<Applicant> _firestoreApplicants = [];

  @override
  void initState() {
    super.initState();
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (!mounted) return;
      _initStream(user?.uid);
    });
    _initStream(FirebaseAuth.instance.currentUser?.uid);
  }

  void _initStream(String? uid) {
    _sub?.cancel();
    if (uid == null || uid.isEmpty) {
      if (mounted) setState(() => _firestoreApplicants = []);
      return;
    }

    _sub = FirestoreService().streamEmployerApplications(uid).listen(
      (remote) {
        if (!mounted) return;
        setState(() {
          _firestoreApplicants = remote.map((doc) {
            final name = (doc['fullName'] ?? doc['applicantName'] ?? 'Applicant').toString().trim();
            final parts = name.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
            final initials = parts.length >= 2
                ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
                : (parts.isNotEmpty && parts[0].isNotEmpty
                    ? parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase()
                    : 'AP');

            List<String> skills = [];
            if (doc['skillList'] is List) {
              skills = List<String>.from((doc['skillList'] as List).map((e) => e.toString()));
            } else if (doc['skills'] is List) {
              skills = List<String>.from((doc['skills'] as List).map((e) => e.toString()));
            } else if (doc['skills'] != null && doc['skills'].toString().trim().isNotEmpty) {
              skills = doc['skills'].toString().split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
            }

            final skillsStr = doc['skills'] is String && (doc['skills'] as String).isNotEmpty
                ? doc['skills'] as String
                : skills.join(', ');

            return Applicant(
              id: (doc['id'] ?? '').toString(),
              name: name.isNotEmpty ? name : 'Applicant',
              initials: initials,
              appliedDate: (doc['appliedDate'] ?? doc['date'] ?? doc['availableDate'] ?? doc['postedDate'] ?? 'Recent').toString(),
              experience: (doc['experience'] ?? 'Not specified').toString(),
              skills: skillsStr,
              status: (doc['status'] ?? 'Applied').toString(),
              email: (doc['email'] ?? doc['applicantEmail'] ?? '').toString(),
              phone: (doc['phone'] ?? doc['applicantPhone'] ?? '').toString(),
              currentCompany: (doc['company'] ?? 'Previous Employer').toString(),
              position: (doc['title'] ?? doc['jobTitle'] ?? 'Applicant').toString(),
              skillList: skills,
              coverLetter: (doc['coverLetter'] ?? '').toString(),
            );
          }).toList();
        });
      },
      onError: (_) {
        if (mounted) setState(() => _firestoreApplicants = []);
      },
    );
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _sub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  final List<Applicant> applicants = [];

  List<Applicant> get allApplicants => _firestoreApplicants;

  List<Applicant> get filteredApplicants {
    final query = _searchController.text.trim().toLowerCase();
    List<Applicant> list;
    switch (selectedFilter) {
      case "New":
        list = allApplicants
            .where(
              (a) =>
          a.status != "Shortlisted" &&
              a.status != "Rejected",
        )
            .toList();
        break;

      case "Shortlisted":
        list = allApplicants
            .where((a) => a.status == "Shortlisted")
            .toList();
        break;

      case "Rejected":
        list = allApplicants
            .where((a) => a.status == "Rejected")
            .toList();
        break;

      default:
        list = allApplicants;
    }

    if (query.isEmpty) return list;
    return list.where((a) {
      return a.name.toLowerCase().contains(query) ||
          a.position.toLowerCase().contains(query) ||
          a.skills.toLowerCase().contains(query) ||
          a.email.toLowerCase().contains(query);
    }).toList();
  }

  void updateApplicantStatus(
      Applicant applicant,
      String newStatus,
      ) {
    setState(() {
      applicant.status = newStatus;
    });
    if (applicant.id.isNotEmpty) {
      FirestoreService().updateApplicationStatus(applicant.id, newStatus).catchError((_) {});
    }
  }

  void openApplicantDetails(Applicant applicant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ApplicantProfilePage(
          applicant: applicant,
          onStatusChanged: (newStatus) {
            updateApplicantStatus(applicant, newStatus);
          },
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  Widget filterButton(String title) {
    final isSelected = selectedFilter == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = title;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ?blueColor
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF17445B) : borderColor,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : greyColor,
          ),
        ),
      ),
    );
  }

  Widget statusBadge(String status) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case "Shortlisted":
        bgColor = const Color(0xFFDCEBFF);
        textColor = blueColor;
        break;
      case "Rejected":
        bgColor = const Color(0xFFFFDDDD);
        textColor = redColor;
        break;
      case "Interview Scheduled":
        bgColor = const Color(0xFFD7F7E5);
        textColor = greenColor;
        break;
      default:
        bgColor = const Color(0xFFECEFF3);
        textColor = greyColor;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }

  Widget applicantCard(Applicant applicant) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFFE8EBF0),
                child: Text(
                  applicant.initials,
                  style: TextStyle(
                    color: navyColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      applicant.name,
                      style: TextStyle(
                        color: navyColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Applied on ${applicant.appliedDate}",
                      style: TextStyle(
                        color: greyColor,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          RichText(
            text: TextSpan(
              style: TextStyle(
                color: greyColor,
                fontSize: 10,
              ),
              children: [
                const TextSpan(text: "Experience: "),
                TextSpan(
                  text: applicant.experience,
                  style: TextStyle(
                    color: navyColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(
                  text: " • ${applicant.skills}",
                  style: TextStyle(
                    color: navyColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: borderColor),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: statusBadge(applicant.status)),
              GestureDetector(
                onTap: () => openApplicantDetails(applicant),
                child: Row(
                  children: [
                    Text(
                      "View Details",
                      style: TextStyle(
                        color: blueColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Icon(
                      Icons.arrow_forward,
                      size: 13,
                      color: blueColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget topBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 7, 12, 9),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          bottom: BorderSide(
            color: borderColor,
            width: 0.7,
          ),
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EmployeeHomePage(),
                ),
              );
            },
            child: Icon(
              Icons.arrow_back_ios,
              size: 18,
              color: blueColor,
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Applications",
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: fontweight,
                    color: navyColor,
                  ),
                ),
                Text(
                  "${filteredApplicants.length} Candidates",
                  style: TextStyle(
                    fontSize: 10,
                    color: greyColor,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.notifications_none,
            size: 21,
            color: greyColor,
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CompanyProfilePage(),
                ),
              );
            },
            child: Container(
              width: profileSize,
              height: profileSize,
              decoration: BoxDecoration(
                color: avatarColor,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text(
                "TCS",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            topBar(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: borderColor),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: "Search candidates by name, skills or role...",
                    hintStyle: TextStyle(fontSize: 11, color: greyColor),
                    prefixIcon: Icon(Icons.search, size: 18, color: greyColor),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 16),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 9),
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 4,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    filterButton("All"),
                    const SizedBox(width: 7),
                    filterButton("New"),
                    const SizedBox(width: 7),
                    filterButton("Shortlisted"),
                    const SizedBox(width: 7),
                    filterButton("Rejected"),
                  ],
                ),
              ),
            ),
            Expanded(
              child: filteredApplicants.isEmpty
                  ? Center(
                child: Text(
                  "No applications found",
                  style: TextStyle(
                    color: greyColor,
                    fontSize: 12,
                  ),
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                itemCount: filteredApplicants.length,
                itemBuilder: (context, index) {
                  return applicantCard(
                    filteredApplicants[index],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ApplicantProfilePage extends StatefulWidget {
  final Applicant applicant;
  final Function(String) onStatusChanged;

  const ApplicantProfilePage({
    super.key,
    required this.applicant,
    required this.onStatusChanged,
  });

  @override
  State<ApplicantProfilePage> createState() =>
      _ApplicantProfilePageState();
}

class _ApplicantProfilePageState
    extends State<ApplicantProfilePage> {
  final Color greenColor = const Color(0xFF138A43);

  Future<void> changeStatus(String status) async {
    setState(() {
      widget.applicant.status = status;
    });

    widget.onStatusChanged(status);

    if (widget.applicant.id.isNotEmpty) {
      try {
        await FirestoreService().updateApplicationStatus(widget.applicant.id, status);
      } catch (e) {
        // Ignored or logged if needed
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "${widget.applicant.name} marked as $status",
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Widget topBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 7, 12, 9),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          bottom: BorderSide(
            color: borderColor,
            width: 0.7,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Row(
                  children: [
                    Icon(
                      Icons.arrow_back_ios,
                      size: 13,
                      color: blueColor,
                    ),
                    Text(
                      "Back to Apps",
                      style: TextStyle(
                        color: blueColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Icon(
                Icons.notifications_none,
                size: 21,
                color: greyColor,
              ),
              const SizedBox(width: 10),
              const CircleAvatar(
                radius: 13,
                backgroundColor: Color(0xFF397184),
                child: Text(
                  "TCS",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            "Applicant Profile",
            style: TextStyle(
              color: navyColor,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            "Detailed breakdown of candidate",
            style: TextStyle(
              color: greyColor,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  Widget infoItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: greyColor,
            fontSize: 9,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            color: navyColor,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget profileInformationCard() {
    final applicant = widget.applicant;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 9, 12, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: navyColor,
                child: Text(
                  applicant.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      applicant.name,
                      style: TextStyle(
                        color: navyColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          color: greyColor,
                          fontSize: 9,
                        ),
                        children: [
                          const TextSpan(
                            text: "Position Applied: ",
                          ),
                          TextSpan(
                            text: applicant.position,
                            style: TextStyle(
                              color: blueColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Divider(height: 1, color: borderColor),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: infoItem("Email", applicant.email),
              ),
              Expanded(
                child: infoItem("Phone", applicant.phone),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: infoItem(
                  "Experience",
                  applicant.experience,
                ),
              ),
              Expanded(
                child: infoItem(
                  "Current Company",
                  applicant.currentCompany,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget skillsCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 9, 12, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Skills",
            style: TextStyle(
              color: navyColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: widget.applicant.skillList.map((skill) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F3F7),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  skill,
                  style: TextStyle(
                    color: navyColor,
                    fontSize: 9,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget coverLetterCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 9, 12, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Cover Letter Summary",
            style: TextStyle(
              color: navyColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.applicant.coverLetter,
            style: TextStyle(
              color: greyColor,
              fontSize: 10,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  void _showResumeDialog() {
    final fileName = "${widget.applicant.name.replaceAll(" ", "_")}_Resume.pdf";
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        title: Row(
          children: [
            Icon(Icons.description, color: blueColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                fileName,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: navyColor),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Candidate: ${widget.applicant.name}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: navyColor)),
              Text("Position: ${widget.applicant.position}", style: const TextStyle(fontSize: 11)),
              Text("Email: ${widget.applicant.email}", style: const TextStyle(fontSize: 11)),
              Text("Phone: ${widget.applicant.phone}", style: const TextStyle(fontSize: 11)),
              const SizedBox(height: 8),
              Text("Experience: ${widget.applicant.experience}", style: const TextStyle(fontSize: 11)),
              Text("Skills: ${widget.applicant.skills}", style: const TextStyle(fontSize: 11)),
              if (widget.applicant.coverLetter.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text("Cover Letter:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                Text(widget.applicant.coverLetter, style: const TextStyle(fontSize: 10)),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Close", style: TextStyle(fontSize: 11)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: blueColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
            icon: const Icon(Icons.download, size: 14),
            label: const Text("Download", style: TextStyle(fontSize: 11)),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Downloading $fileName..."),
                  backgroundColor: blueColor,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget resumeCard() {
    return GestureDetector(
      onTap: _showResumeDialog,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 9, 12, 0),
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Icon(
              Icons.insert_drive_file_outlined,
              color: blueColor,
              size: 19,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${widget.applicant.name.replaceAll(" ", "_")}_Resume.pdf",
                    style: TextStyle(
                      color: navyColor,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "1.4 MB • PDF Document",
                    style: TextStyle(
                      color: greyColor,
                      fontSize: 8,
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: _showResumeDialog,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: borderColor),
                ),
                child: Text(
                  "View / Download",
                  style: TextStyle(
                    color: blueColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget actionButtons() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
      color: backgroundColor,
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 33,
              child: ElevatedButton(
                onPressed: () => changeStatus("Shortlisted"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: greenColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: const Text(
                  "Shortlist",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: SizedBox(
              height: 33,
              child: ElevatedButton(
                onPressed: () =>
                    changeStatus("Interview Scheduled"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: blueColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: const Text(
                  "Schedule",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: SizedBox(
              height: 33,
              child: ElevatedButton(
                onPressed: () => changeStatus("Rejected"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: redColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: const Text(
                  "Reject",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            topBar(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    profileInformationCard(),
                    skillsCard(),
                    coverLetterCard(),
                    resumeCard(),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            actionButtons(),
          ],
        ),
      ),
    );
  }
}
