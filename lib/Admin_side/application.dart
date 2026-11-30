import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../references/reference.dart';
import '../services/firestore_service.dart';
import 'admin_profile.dart';
import 'application_detail.dart';
import 'application_edit.dart';

class AppsPage extends StatefulWidget {
  const AppsPage({Key? key}) : super(key: key);

  @override
  State<AppsPage> createState() => _AppsPageState();
}

class _AppsPageState extends State<AppsPage> {
  String selectedFilter = 'All';
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> applications = [];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Manage Applications',
              style: TextStyle(
                color: textColor,
                fontSize: fontSize,
                fontWeight: fontweight,
              ),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: Icon(
                    Icons.notifications_none_rounded,
                    color: greyColor,
                    size: 22,
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MyProfilePage(),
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
                      'SA',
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
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search applicants...',
                  hintStyle: TextStyle(color: greyColor),
                  prefixIcon: Icon(Icons.search, color: greyColor),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildFilterChip('All'),
                const SizedBox(width: 8),
                _buildFilterChip('Pending'),
                const SizedBox(width: 8),
                _buildFilterChip('Shortlisted'),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: FirestoreService().streamAllApplications(),
                builder: (context, snapshot) {
                  final firestoreApps = (snapshot.data ?? []).map((doc) {
                    final name = doc['fullName']?.toString() ??
                        doc['applicantName']?.toString() ??
                        doc['name']?.toString() ??
                        'Applicant';
                    final role = doc['role']?.toString() ??
                        doc['jobTitle']?.toString() ??
                        doc['title']?.toString() ??
                        'Applicant';
                    final status = doc['status']?.toString() ?? 'Pending';
                    final date = doc['appliedDate']?.toString() ??
                        doc['date']?.toString() ??
                        doc['availableDate']?.toString() ??
                        'Recent';
                    final email = doc['email']?.toString() ??
                        doc['applicantEmail']?.toString() ??
                        '';
                    final phone = doc['phone']?.toString() ?? '';
                    final resumeName = doc['resumeName']?.toString() ??
                        doc['resume']?.toString() ??
                        'Resume.pdf';
                    final resumeSize = doc['resumeSize']?.toString() ?? 'PDF • 1.2 MB';

                    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
                    final initials = words.isNotEmpty
                        ? words.map((w) => w[0]).take(2).join('').toUpperCase()
                        : 'AP';

                    return <String, dynamic>{
                      'id': doc['id'] ?? '',
                      'name': name,
                      'role': role,
                      'initials': initials,
                      'status': status,
                      'date': date,
                      'email': email,
                      'phone': phone,
                      'resumeName': resumeName,
                      'resumeSize': resumeSize,
                      'notes': doc['notes']?.toString() ?? '',
                    };
                  }).toList();

                  final query = searchController.text.toLowerCase().trim();
                  var filteredApps = firestoreApps.where((app) {
                    if (query.isNotEmpty) {
                      final nameMatch = (app['name'] as String).toLowerCase().contains(query);
                      final roleMatch = (app['role'] as String).toLowerCase().contains(query);
                      if (!nameMatch && !roleMatch) return false;
                    }
                    if (selectedFilter != 'All') {
                      return (app['status'] as String).toLowerCase() == selectedFilter.toLowerCase();
                    }
                    return true;
                  }).toList();

                  if (filteredApps.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.description_outlined, size: 48, color: greyColor),
                          const SizedBox(height: 12),
                          Text(
                            'No applications found',
                            style: TextStyle(fontSize: 16, color: greyColor, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: filteredApps.length,
                    itemBuilder: (context, index) {
                      final app = filteredApps[index];

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ApplicationDetail(
                                appData: app,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    backgroundColor: avatarColor,
                                    child: Text(
                                      app['initials'],
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          app['name'],
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: textColor,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          app['role'],
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: greyColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _buildStatusBadge(app['status']),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12.0,
                                ),
                                child: Divider(
                                  color: borderColor,
                                  height: 1,
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Applied: ${app['date']}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: greyColor,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          Icons.edit_outlined,
                                          size: 20,
                                          color: blueColor,
                                        ),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  EditApplicationPage(appData: app),
                                            ),
                                          );
                                        },
                                        constraints: const BoxConstraints(),
                                        padding: const EdgeInsets.all(8),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: Icon(
                                          Icons.delete_outline,
                                          size: 20,
                                          color: redColor,
                                        ),
                                        onPressed: () async {
                                          final docId = app['id']?.toString() ?? '';
                                          if (docId.isEmpty) return;
                                          final confirm = await showDialog<bool>(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                              title: const Text('Delete Application'),
                                              content: Text('Are you sure you want to delete application for ${app['name']}?'),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.pop(ctx, false),
                                                  child: const Text('Cancel'),
                                                ),
                                                TextButton(
                                                  onPressed: () => Navigator.pop(ctx, true),
                                                  child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                                ),
                                              ],
                                            ),
                                          );
                                          if (confirm == true) {
                                            await FirebaseFirestore.instance.collection('applications').doc(docId).delete();
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Application deleted successfully')),
                                              );
                                            }
                                          }
                                        },
                                        constraints: const BoxConstraints(),
                                        padding: const EdgeInsets.all(8),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = selectedFilter == label;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          selectedFilter = label;
        });
      },
      selectedColor: blueColor,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : textColor,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? primaryBlue : borderColor,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color badgeTextColor;

    if (status == 'Pending') {
      bgColor = const Color(0xFFFEF9C3);
      badgeTextColor = const Color(0xFFCA8A04);
    } else if (status == 'Reviewed') {
      bgColor = chipColor;
      badgeTextColor = blueColor;
    } else {
      bgColor = const Color(0xFFFEE2E2);
      badgeTextColor = redColor;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: badgeTextColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}