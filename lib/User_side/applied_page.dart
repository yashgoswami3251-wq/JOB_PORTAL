
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../references/reference.dart';
import '../services/firestore_service.dart';

class AppliedPages extends StatefulWidget {
  final Map<String, dynamic>? appliedJob;

  const AppliedPages({
    super.key,
    this.appliedJob,
  });

  @override
  State<AppliedPages> createState() => _AppliedPagesState();
}

class _AppliedPagesState extends State<AppliedPages> {
  int selectedFilter = 0;
  StreamSubscription? _sub;
  List<Map<String, dynamic>> _firestoreApps = [];

  late List<Map<String, dynamic>> applications;

  @override
  void initState() {
    super.initState();

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _sub = FirestoreService().streamUserApplications(uid).listen((remote) {
        if (mounted) {
          setState(() {
            _firestoreApps = remote.map((a) {
              final comp = a["company"]?.toString() ?? "Company";
              final short = a["shortName"] ?? (comp.length > 3 ? comp.substring(0, 3).toUpperCase() : comp.toUpperCase());
              final status = a["status"]?.toString() ?? "Applied";

              Color statusColor = const Color(0xFF1D4ED8);
              Color statusBg = const Color(0xFFDCEAFF);
              if (status == "Interview Scheduled") {
                statusColor = const Color(0xFF008A3E);
                statusBg = const Color(0xFFDDF8E8);
              } else if (status == "Shortlisted") {
                statusColor = const Color(0xFFE77B00);
                statusBg = const Color(0xFFFFF0BF);
              } else if (status == "Rejected") {
                statusColor = const Color(0xFFDC2626);
                statusBg = const Color(0xFFFEE2E2);
              }

              return {
                "shortName": short,
                "company": comp,
                "title": a["title"] ?? a["jobTitle"] ?? "Position",
                "date": a["date"] ?? a["appliedDate"] ?? "Recent",
                "status": status,
                "companyColor": const Color(0xFF2864E8),
                "companyBackground": const Color(0xFFEFF5FF),
                "statusColor": statusColor,
                "statusBackground": statusBg,
              };
            }).toList();
          });
        }
      });
    }

    applications = [];

    if (widget.appliedJob != null) {
      final job = widget.appliedJob!;

      applications.insert(0, {
        "shortName": job["shortName"],
        "company": job["company"],
        "title": job["title"],
        "date": "Today",
        "status": "Applied",
        "companyColor": job["companyColor"],
        "companyBackground": job["companyBackground"],
        "statusColor": const Color(0xFF1D4ED8),
        "statusBackground": const Color(0xFFDCEAFF),
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  List<Map<String, dynamic>> get allApplications => _firestoreApps;

  List<Map<String, dynamic>> get filteredApplications {
    if (selectedFilter == 0) {
      return allApplications;
    }

    if (selectedFilter == 1) {
      return allApplications
          .where((application) => application["status"] == "Applied")
          .toList();
    }

    if (selectedFilter == 2) {
      return allApplications
          .where(
            (application) =>
        application["status"] == "Interview Scheduled",
      )
          .toList();
    }

    if (selectedFilter == 3) {
      return allApplications
          .where((application) => application["status"] == "Shortlisted")
          .toList();
    }

    return allApplications;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: const BoxDecoration(
                color: Color(0xFFFFFCF7),
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFFE8E8E8),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    "My Application",
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: fontweight,
                      color: navyColor,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3D687A),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          "RS",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _filterButton(
                            title: "All",
                            index: 0,
                          ),
                          const SizedBox(width: 8),
                          _filterButton(
                            title: "Applied",
                            index: 1,
                          ),
                          const SizedBox(width: 8),
                          _filterButton(
                            title: "Interview",
                            index: 2,
                          ),
                          const SizedBox(width: 8),
                          _filterButton(
                            title: "Shortlisted",
                            index: 3,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (filteredApplications.isEmpty)
                      _emptyWidget()
                    else
                      Column(
                        children: List.generate(
                          filteredApplications.length,
                              (index) {
                            final application =
                            filteredApplications[index];

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 13),
                              child: _applicationCard(
                                application: application,
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 20),
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedFilter = 0;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterButton({
    required String title,
    required int index,
  }) {
    final bool selected = selectedFilter == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = index;
        });
      },
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? blueColor : Colors.white,
          border: Border.all(
            color: selected ? blueColor : const Color(0xFFDDE1E7),
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? Colors.white : const Color(0xFF687386),
            ),
          ),
        ),
      ),
    );
  }

  Widget _applicationCard({
    required Map<String, dynamic> application,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: application["companyBackground"],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                application["shortName"],
                style: TextStyle(
                  color: application["companyColor"],
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  application["title"],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF17233B),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  "${application["company"]} • Applied ${application["date"]}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF7B808A),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: application["statusBackground"],
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              application["status"],
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: application["statusColor"],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyWidget() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(
            Icons.work_outline,
            size: 55,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 15),
          const Text(
            "No Applications Found",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF17233B),
            ),
          ),
        ],
      ),
    );
  }
}
