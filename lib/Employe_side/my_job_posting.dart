import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:job_portal/Employe_side/profile.dart';
import '../references/reference.dart';
import '../services/firestore_service.dart';
import 'edit_job.dart';
import 'homepage.dart';

class MyJobPostingsPage extends StatefulWidget {
  const MyJobPostingsPage({super.key});

  @override
  State<MyJobPostingsPage> createState() => _MyJobPostingsPageState();
}

class _MyJobPostingsPageState extends State<MyJobPostingsPage> {
  String selectedFilter = "All";
  StreamSubscription? _jobsSub;
  StreamSubscription<User?>? _authSub;
  List<Map<String, dynamic>> _firestoreJobs = [];

  List<Map<String, dynamic>> get jobs => _firestoreJobs;

  @override
  void initState() {
    super.initState();
    _initJobStream();
    _authSub = FirebaseAuth.instance.userChanges().listen((user) {
      if (user != null && mounted) {
        _initJobStream(user.uid);
      }
    });
  }

  void _initJobStream([String? uid]) {
    final currentUid = uid ?? FirebaseAuth.instance.currentUser?.uid;
    if (currentUid != null) {
      _jobsSub?.cancel();
      _jobsSub = FirestoreService().streamEmployerJobs(currentUid).listen((remoteJobs) {
        if (mounted) {
          setState(() {
            _firestoreJobs = remoteJobs;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _jobsSub?.cancel();
    super.dispose();
  }

  int getCount(String filter) {
    if (filter == "All") {
      return jobs.length;
    }

    return jobs.where((job) {
      return (job["status"] ?? "Active").toString().toLowerCase() ==
          filter.toLowerCase();
    }).length;
  }

  List<Map<String, dynamic>> get filteredJobs {
    if (selectedFilter == "All") {
      return jobs;
    }

    return jobs.where((job) {
      return (job["status"] ?? "Active").toString().toLowerCase() ==
          selectedFilter.toLowerCase();
    }).toList();
  }


  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        16,
        10,
        16,
        10,
      ),
      color: backgroundColor,
      child: Row(
        children: [
          InkWell(
            onTap: (){
              Navigator.push(context, MaterialPageRoute(builder: (context)=>EmployeeHomePage()));
            },
            child: Icon(
              Icons.arrow_back_ios,
              size: 20,
              color: blueColor,
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "My Job Postings",
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: fontweight,
                    color: navyColor,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  "Manage and track your job postings",
                  style: TextStyle(
                    fontSize: 11,
                    color: greyColor,
                  ),
                ),
              ],
            ),
          ),

          Icon(
            Icons.notifications_none_rounded,
            size: 21,
            color: greyColor,
          ),

          const SizedBox(width: 12),

          InkWell(
            onTap: (){
              Navigator.push(context, MaterialPageRoute(builder: (context)=>CompanyProfilePage()));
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
                'TCS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget buildFilterTabs() {
    final filters = [
      "All",
      "Active",
      "Closed",
      "Draft",
    ];

    return SizedBox(
      height: 43,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
        ),
        itemCount: filters.length,
        separatorBuilder: (context, index) {
          return const SizedBox(width: 8);
        },
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = selectedFilter == filter;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedFilter = filter;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? bottomColor
                    : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelected
                      ? bottomColor
                      : borderColor,
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  "$filter (${getCount(filter)})",
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: isSelected
                        ? Colors.white
                        : greyColor,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }


  Widget buildStatusBadge(String status) {
    Color background;
    Color text;

    if (status == "Active") {
      background = const Color(0xFFDDF7E7);
      text = const Color(0xFF16803C);
    } else if (status == "Closed") {
      background = const Color(0xFFFFDFDF);
      text = const Color(0xFFD62828);
    } else {
      background = const Color(0xFFFFE9B8);
      text = const Color(0xFFB77900);
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: text,
        ),
      ),
    );
  }


  Widget buildJobCard(
      Map<String, dynamic> job,
      ) {
    final String title = (job["title"] ?? "Untitled Job").toString();
    final String location = (job["location"] ?? "Not specified").toString();
    final String salary = (job["salary"] ?? "Competitive").toString();
    final dynamic rawApps = job["applications"] ?? job["applicants"] ?? 0;
    final String applications = rawApps is String && rawApps.contains("Application")
        ? rawApps
        : "$rawApps Applications";
    final String status = (job["status"] ?? "Active").toString();
    final String jobId = (job["id"] ?? "").toString();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(
        bottom: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [

          Padding(
            padding: const EdgeInsets.fromLTRB(
              12,
              12,
              8,
              10,
            ),
            child: Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: navyColor,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                buildStatusBadge(status),
              ],
            ),
          ),


          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    location,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      color: greyColor,
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                  ),
                  child: Text(
                    "•",
                    style: TextStyle(
                      fontSize: 10,
                      color: greyColor,
                    ),
                  ),
                ),

                Flexible(
                  child: Text(
                    salary,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      color: greyColor,
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                  ),
                  child: Text(
                    "•",
                    style: TextStyle(
                      fontSize: 10,
                      color: greyColor,
                    ),
                  ),
                ),

                Flexible(
                  child: Text(
                    applications,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: blueColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),


          Divider(
            height: 1,
            thickness: 1,
            color: borderColor,
          ),


          SizedBox(
            height: 35,
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      String reqsString = '';
                      if (job['requirements'] is List) {
                        reqsString = (job['requirements'] as List).join(', ');
                      } else if (job['requirements'] != null) {
                        reqsString = job['requirements'].toString();
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditJobPage(
                            jobId: jobId,
                            jobTitle: title,
                            company: (job["company"] ?? "").toString(),
                            location: location,
                            salaryMin: (job["salaryMin"] ?? "").toString(),
                            salaryMax: (job["salaryMax"] ?? "").toString(),
                            category: (job["category"] ?? "IT & Software").toString(),
                            jobType: (job["type"] ?? job["jobType"] ?? "Full-time").toString(),
                            description: (job["description"] ?? "").toString(),
                            requirements: reqsString,
                            qualifications: (job["qualifications"] ?? "").toString(),
                            deadline: (job["deadline"] ?? "").toString(),
                            status: status,
                          ),
                        ),
                      );
                    },
                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.start,
                      children: [
                        const SizedBox(width: 12),

                        Icon(
                          Icons.edit_outlined,
                          size: 15,
                          color: blueColor,
                        ),

                        const SizedBox(width: 4),

                        Text(
                          "Edit",
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: blueColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Expanded(
                  child: InkWell(
                    onTap: () {
                      if (status == "Active") {
                        deactivateJob(job);
                      } else {
                        deleteJob(job);
                      }
                    },
                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.end,
                      children: [
                        Icon(
                          status == "Active"
                              ? Icons.power_settings_new
                              : Icons.delete_outline,
                          size: 16,
                          color: const Color(0xFFD62828),
                        ),

                        const SizedBox(width: 4),

                        Text(
                          status == "Active"
                              ? "Deactivate"
                              : "Delete",
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFD62828),
                          ),
                        ),

                        const SizedBox(width: 12),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  void editJob(Map<String, dynamic> job) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Edit ${job["title"]}",
        ),
        duration: const Duration(seconds: 1),
      ),
    );

  }


  Future<void> deactivateJob(Map<String, dynamic> job) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Deactivate Job",
          ),

          content: Text(
            "Are you sure you want to deactivate \"${job["title"] ?? "this job"}\"?",
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: Text(
                "Cancel",
                style: TextStyle(
                  color: greyColor,
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                "Deactivate",
                style: TextStyle(
                  color: Color(0xFFD62828),
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true && mounted) {
      final jobId = job['id']?.toString();
      if (jobId != null && jobId.isNotEmpty) {
        try {
          await FirebaseFirestore.instance.collection('jobs').doc(jobId).update({
            'status': 'Closed',
            'updatedAt': FieldValue.serverTimestamp(),
          });
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Job deactivated successfully"),
              backgroundColor: Colors.green,
            ),
          );
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Failed to deactivate job: $e"),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        setState(() {
          job["status"] = "Closed";
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Job deactivated successfully",
            ),
          ),
        );
      }
    }
  }

  Future<void> deleteJob(Map<String, dynamic> job) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Delete Job",
          ),

          content: Text(
            "Are you sure you want to permanently delete \"${job["title"] ?? "this job"}\"?",
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: Text(
                "Cancel",
                style: TextStyle(
                  color: greyColor,
                ),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                "Delete",
                style: TextStyle(
                  color: Color(0xFFD62828),
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true && mounted) {
      final jobId = job['id']?.toString();
      if (jobId != null && jobId.isNotEmpty) {
        try {
          await FirebaseFirestore.instance.collection('jobs').doc(jobId).delete();
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Job deleted successfully"),
              backgroundColor: Colors.green,
            ),
          );
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Failed to delete job: $e"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }


  Widget buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(
          top: 80,
        ),
        child: Column(
          children: [
            Icon(
              Icons.work_outline,
              size: 45,
              color: borderColor,
            ),

            const SizedBox(height: 12),

            Text(
              "No job postings found",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: navyColor,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              "There are no $selectedFilter job postings.",
              style: TextStyle(
                fontSize: 10,
                color: greyColor,
              ),
            ),
          ],
        ),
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
            buildHeader(),

            const SizedBox(height: 3),

            buildFilterTabs(),

            const SizedBox(height: 4),

            Expanded(
              child: filteredJobs.isEmpty
                  ? buildEmptyState()
                  : ListView.builder(
                physics:
                const BouncingScrollPhysics(),

                padding: const EdgeInsets.fromLTRB(
                  16,
                  5,
                  16,
                  20,
                ),

                itemCount: filteredJobs.length,

                itemBuilder: (context, index) {
                  return buildJobCard(
                    filteredJobs[index],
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