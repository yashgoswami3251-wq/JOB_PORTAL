import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../references/reference.dart';
import '../services/firestore_service.dart';

import 'saved_page.dart';
import 'applied_page.dart';
import 'find_jobs.dart';
import 'job_details_page.dart';
import 'profile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {


  int selectedIndex = 0;




  void _onBottomItemTap(int index) {
    setState(() {
      selectedIndex = index;
    });
  }


  void _goToAppliedPage() {
    setState(() {
      selectedIndex = 2;
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,


      body: IndexedStack(
        index: selectedIndex,

        children: [


          _buildHomePage(),


          findjobes(
            onApply: _goToAppliedPage,
          ),

          const AppliedPages(),


          SavedPage(
            onApply: _goToAppliedPage,
          ),


          const ProfilePage(),
        ],
      ),


      bottomNavigationBar: Container(
        height: 72,
        width: double.infinity,

        decoration: BoxDecoration(
          color: bottomColor,

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 6,
              offset: const Offset(0, -2),
            ),
          ],
        ),

        child: Row(
          children: [


            Expanded(
              child: _bottomItem(
                icon: Icons.home_outlined,
                title: "Home",
                index: 0,
              ),
            ),


            Expanded(
              child: _bottomItem(
                icon: Icons.search,
                title: "Find Jobs",
                index: 1,
              ),
            ),


            Expanded(
              child: _bottomItem(
                icon: Icons.description_outlined,
                title: "Applied",
                index: 2,
              ),
            ),


            Expanded(
              child: _bottomItem(
                icon: Icons.bookmark_border,
                title: "Saved",
                index: 3,
              ),
            ),


            Expanded(
              child: _bottomItem(
                icon: Icons.person_outline,
                title: "Profile",
                index: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomePage() {
    return SafeArea(
      child: Column(
        children: [

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),

              padding: const EdgeInsets.fromLTRB(
                15,
                10,
                15,
                20,
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [


                  Row(
                    children: [


                      Text(
                        "HireHub",
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight: fontweight,
                          color: navyColor,
                        ),
                      ),

                      const Spacer(),



                      GestureDetector(
                        onTap: () {


                          setState(() {
                            selectedIndex = 4;
                          });
                        },

                        child: Container(
                          width: 40,
                          height: 40,

                          decoration: const BoxDecoration(
                            color: Color(0xFF3D687A),
                            shape: BoxShape.circle,
                          ),

                          child: Center(
                            child: Builder(
                              builder: (context) {
                                final user = FirebaseAuth.instance.currentUser;
                                String initials = "U";
                                if (user?.displayName != null && user!.displayName!.trim().isNotEmpty) {
                                  final parts = user.displayName!.trim().split(RegExp(r'\s+'));
                                  if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
                                    initials = "${parts[0][0]}${parts[1][0]}".toUpperCase();
                                  } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
                                    initials = parts[0][0].toUpperCase();
                                  }
                                } else if (user?.email != null && user!.email!.isNotEmpty) {
                                  initials = user.email![0].toUpperCase();
                                }
                                return Text(
                                  initials,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),


                  Builder(
                    builder: (context) {
                      final user = FirebaseAuth.instance.currentUser;
                      String displayName = user?.displayName ?? "";
                      if (displayName.isEmpty && user?.email != null && user!.email!.isNotEmpty) {
                        final localPart = user.email!.split('@').first;
                        displayName = localPart.isNotEmpty
                            ? localPart[0].toUpperCase() + localPart.substring(1)
                            : "";
                      }
                      final welcomeText = displayName.isNotEmpty
                          ? "Welcome back, $displayName!"
                          : "Welcome back!";
                      return Text(
                        welcomeText,
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: navyColor,
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    "Your job search is looking great. Here is what is "
                        "happening with your applications today.",
                    style: TextStyle(
                      fontSize: 14.5,
                      height: 1.4,
                      color: Color(0xFF7B808A),
                    ),
                  ),

                  const SizedBox(height: 18),



                  Row(
                    children: [


                      Expanded(
                        child: _statCard(
                          icon: Icons.description_outlined,
                          iconColor: const Color(0xFF2864E8),
                          iconBackground: const Color(0xFFEFF5FF),
                          title: "Sent",
                          value: "12",
                        ),
                      ),

                      const SizedBox(width: 8),


                      Expanded(
                        child: _statCard(
                          icon: Icons.calendar_month_outlined,
                          iconColor: const Color(0xFF00B889),
                          iconBackground: const Color(0xFFE8FAF4),
                          title: "Interviews",
                          value: "3",
                        ),
                      ),

                      const SizedBox(width: 8),


                      Expanded(
                        child: _statCard(
                          icon: Icons.notifications_active_outlined,
                          iconColor: const Color(0xFFFFA000),
                          iconBackground: const Color(0xFFFFF5E3),
                          title: "Job Alerts",
                          value: "5",
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  Text(
                    "Recommended Jobs",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: navyColor,
                    ),
                  ),

                  const SizedBox(height: 12),

                  StreamBuilder<List<Map<String, dynamic>>>(
                    stream: FirestoreService().streamActiveJobs(),
                    builder: (context, snapshot) {
                      final displayJobs = snapshot.data ?? [];

                      if (snapshot.connectionState == ConnectionState.waiting && displayJobs.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      if (displayJobs.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          alignment: Alignment.center,
                          child: Text(
                            'No active jobs available right now',
                            style: TextStyle(color: greyColor, fontSize: 13),
                          ),
                        );
                      }

                      return Column(
                        children: displayJobs.map((job) {
                          final shortName = (job['shortName'] ??
                                  (job['company'] != null && job['company'].toString().isNotEmpty
                                      ? job['company'].toString().substring(0, job['company'].toString().length > 3 ? 3 : job['company'].toString().length).toUpperCase()
                                      : 'JB'))
                              .toString();
                          final compColor = job['companyColor'] is Color ? job['companyColor'] as Color : blueColor;
                          final compBg = job['companyBackground'] is Color ? job['companyBackground'] as Color : chipColor;
                          final jType = (job['type'] ?? 'Full Time').toString();
                          final jTypeColor = job['typeColor'] is Color ? job['typeColor'] as Color : blueColor;
                          final jTypeBg = job['typeBackground'] is Color ? job['typeBackground'] as Color : chipColor;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _jobCard(
                              companyShortName: shortName,
                              companyColor: compColor,
                              companyBackground: compBg,
                              jobTitle: (job['title'] ?? 'Job Title').toString(),
                              companyName: (job['company'] ?? 'Company').toString(),
                              location: (job['location'] ?? 'Location').toString(),
                              salary: (job['salary'] ?? 'Competitive').toString(),
                              jobType: jType,
                              jobTypeColor: jTypeColor,
                              jobTypeBackground: jTypeBg,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => JobDetailsPage(
                                      job: job,
                                      onApply: _goToAppliedPage,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),

                  const SizedBox(height: 22),


                  Container(
                    width: double.infinity,

                    padding: const EdgeInsets.all(15),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      border: Border.all(
                        color: borderColor,
                      ),

                      borderRadius: BorderRadius.circular(12),
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [

                        Text(
                          "Recent Application Activity",
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: navyColor,
                          ),
                        ),

                        const SizedBox(height: 15),


                        _activityItem(
                          color: const Color(0xFF00B889),
                          title: "Interview scheduled at Infosys",
                          date: "Jan 25, 2024",
                        ),

                        const SizedBox(height: 12),


                        _activityItem(
                          color: const Color(0xFF2864E8),
                          title:
                          "Applied for Senior React Developer at TCS",
                          date: "Jan 22, 2024",
                        ),

                        const SizedBox(height: 12),


                        _activityItem(
                          color: const Color(0xFFFF9800),
                          title:
                          "Shortlisted as Data Analyst at Wipro",
                          date: "Feb 1, 2024",
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _bottomItem({
    required IconData icon,
    required String title,
    required int index,
  }) {

    final bool selected = selectedIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,

      onTap: () {
        _onBottomItemTap(index);
      },

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [


          Container(
            width: 60,
            height: 32,

            decoration: BoxDecoration(
              color: selected
                  ? const Color(0xFF286078) : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
            ),

            child: Icon(
              icon,
              size: 21,

              color: selected
                  ? Colors.white
                  : const Color(0xFFB8D0DC),
            ),
          ),

          const SizedBox(height: 2),


          Text(
            title,

            style: TextStyle(
              fontSize: 10,

              color: selected
                  ? Colors.white
                  : const Color(0xFFB8D0DC),

              fontWeight: selected
                  ? FontWeight.w600
                  : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }


  Widget _statCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
    required String title,
    required String value,
  }) {

    return Container(
      height: 68,

      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        border: Border.all(
          color: borderColor,
        ),

        borderRadius: BorderRadius.circular(10),
      ),

      child: Row(
        children: [


          Container(
            width: 30,
            height: 30,

            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),

            child: Icon(
              icon,
              size: 17,
              color: iconColor,
            ),
          ),

          const SizedBox(width: 7),


          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Text(
                  title,

                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF7B808A),
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  value,

                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: navyColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _jobCard({
    required String companyShortName,
    required Color companyColor,
    required Color companyBackground,
    required String jobTitle,
    required String companyName,
    required String location,
    required String salary,
    required String jobType,
    required Color jobTypeColor,
    required Color jobTypeBackground,
    VoidCallback? onTap,
  }) {

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: double.infinity,

        padding: const EdgeInsets.all(15),

        decoration: BoxDecoration(
          color: Colors.white,

          border: Border.all(
            color: borderColor,
          ),

          borderRadius: BorderRadius.circular(12),
        ),

        child: Column(
          children: [

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [


                Container(
                  width: 52,
                  height: 52,

                  decoration: BoxDecoration(
                    color: companyBackground,
                    borderRadius: BorderRadius.circular(9),
                  ),

                  child: Center(
                    child: Text(
                      companyShortName,

                      style: TextStyle(
                        color: companyColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),


                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      Text(
                        jobTitle,

                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,

                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: navyColor,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        "$companyName • $location",

                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF7B808A),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 6),


                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),

                  decoration: BoxDecoration(
                    color: jobTypeBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: Text(
                    jobType,

                    style: TextStyle(
                      fontSize: 10,
                      color: jobTypeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 13),


            Align(
              alignment: Alignment.centerLeft,

              child: Text(
                salary,

                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: navyColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _activityItem({
    required Color color,
    required String title,
    required String date,
  }) {

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [


        Container(
          margin: const EdgeInsets.only(top: 5),

          width: 9,
          height: 9,

          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),

        const SizedBox(width: 11),


        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Text(
                title,

                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF17233B),
                ),
              ),

              const SizedBox(height: 3),

              Text(
                date,

                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF8A909A),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}