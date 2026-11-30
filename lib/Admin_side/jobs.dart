import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:job_portal/Admin_side/jobs_edit.dart';
import '../references/reference.dart';
import '../services/firestore_service.dart';
import 'admin_profile.dart';
import 'job_detail.dart';

class JobsPage extends StatefulWidget {
  const JobsPage({super.key});

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _statusBackground(String status) {
    switch (status) {
      case 'Active':
        return const Color(0xFFE5F9EC);
      case 'Closed':
        return const Color(0xFFFFEEEE);
      default:
        return const Color(0xFFFFF4D9);
    }
  }

  Color _statusForeground(String status) {
    switch (status) {
      case 'Active':
        return const Color(0xFF168348);
      case 'Closed':
        return redColor;
      default:
        return const Color(0xFF9A6700);
    }
  }

  void _openDetails(Map<String, dynamic> job) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JobDetailPage(job: job),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> _confirmDelete(Map<String, dynamic> job) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete job?'),
        content: Text(
          'Are you sure you want to remove "${job['title']}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final jobId = job['id']?.toString();
      if (jobId != null && jobId.isNotEmpty) {
        try {
          await FirebaseFirestore.instance.collection('jobs').doc(jobId).delete();
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Job deleted from Firestore'),
              backgroundColor: Colors.green,
            ),
          );
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete job: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['All', 'Active', 'Closed', 'Pending'];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 16,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Manage Jobs',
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 2, 14, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              style: TextStyle(
                color: textColor,
                fontSize: 12,
              ),
              decoration: InputDecoration(
                hintText: 'Search jobs...',
                hintStyle: TextStyle(
                  color: greyColor,
                  fontSize: 12,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: greyColor,
                  size: 18,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 12,
                ),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: blueColor, width: 1.2),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 32,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = filters[index];
                final selected = _selectedFilter == filter;

                return ChoiceChip(
                  label: Text(filter),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() {
                      _selectedFilter = filter;
                    });
                  },
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : textColor,
                    fontSize: 10,
                    fontWeight:
                    selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                  backgroundColor: Colors.white,
                  selectedColor: blueColor,
                  side: BorderSide(
                    color: selected ? blueColor : borderColor,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: FirestoreService().streamAllJobs(),
              builder: (context, snapshot) {
                final remoteJobs = snapshot.data ?? [];
                final allJobs = remoteJobs;

                final query = _searchController.text.trim().toLowerCase();
                final filteredJobs = allJobs.where((job) {
                  final title = (job['title'] ?? '').toString().toLowerCase();
                  final company = (job['company'] ?? '').toString().toLowerCase();
                  final location = (job['location'] ?? '').toString().toLowerCase();

                  final matchesQuery = query.isEmpty ||
                      title.contains(query) ||
                      company.contains(query) ||
                      location.contains(query);

                  final jobStatus = (job['status'] ?? 'Active').toString().toLowerCase();
                  final matchesFilter = _selectedFilter == 'All' ||
                      jobStatus == _selectedFilter.toLowerCase();

                  return matchesQuery && matchesFilter;
                }).toList();

                if (snapshot.connectionState == ConnectionState.waiting && remoteJobs.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (filteredJobs.isEmpty) {
                  return Center(
                    child: Text(
                      'No jobs found',
                      style: TextStyle(
                        color: greyColor,
                        fontSize: 13,
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                  itemCount: filteredJobs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 9),
                  itemBuilder: (context, index) {
                    final job = filteredJobs[index];
                    final statusStr = (job['status'] ?? 'Active').toString();

                    return _JobCard(
                      job: job,
                      statusBackground: _statusBackground(statusStr),
                      statusForeground: _statusForeground(statusStr),
                      onTap: () => _openDetails(job),
                      onDelete: () => _confirmDelete(job),
                      onEdit: () {
                        String reqsString = '';
                        if (job['requirements'] is List) {
                          reqsString = (job['requirements'] as List).join('\n');
                        } else if (job['requirements'] != null) {
                          reqsString = job['requirements'].toString();
                        }

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditJobPage(
                              jobId: job['id']?.toString() ?? '',
                              jobTitle: job['title']?.toString() ?? '',
                              company: job['company']?.toString() ?? '',
                              location: job['location']?.toString() ?? '',
                              salaryMin: job['salaryMin']?.toString() ?? '',
                              salaryMax: job['salaryMax']?.toString() ?? '',
                              salaryPeriod: job['salaryPeriod']?.toString() ?? 'year',
                              description: job['description']?.toString() ?? '',
                              requirements: reqsString,
                              qualifications: job['qualifications']?.toString() ?? '',
                              deadline: job['deadline']?.toString() ?? '',
                              status: statusStr,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  final Map<String, dynamic> job;
  final Color statusBackground;
  final Color statusForeground;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _JobCard({
    required this.job,
    required this.statusBackground,
    required this.statusForeground,
    required this.onTap,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final title = (job['title'] ?? 'Untitled Job').toString();
    final company = (job['company'] ?? 'Company').toString();
    final status = (job['status'] ?? 'Active').toString();
    final location = (job['location'] ?? 'Not specified').toString();
    final salary = (job['salary'] ?? 'Competitive').toString();
    final posted = (job['postedDate'] ?? job['posted'] ?? 'Recent').toString();
    final apps = (job['applicants'] ?? job['applicationsCount'] ?? 0).toString();

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          company,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: greyColor,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statusBackground,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusForeground,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(height: 1, color: borderColor),
              const SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: _InfoText(
                      label: 'Location: ',
                      value: location,
                    ),
                  ),
                  _InfoText(
                    label: 'Salary: ',
                    value: salary,
                    alignEnd: true,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: _InfoText(
                      label: 'Posted: ',
                      value: posted,
                    ),
                  ),
                  Text(
                    '$apps apps',
                    style: TextStyle(
                      color: blueColor,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Divider(height: 1, color: borderColor),
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: onTap,
                      child: Text(
                        'View Details',
                        style: TextStyle(
                          color: blueColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onEdit,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 30,
                      minHeight: 28,
                    ),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: blueColor,
                    ),
                  ),
                  IconButton(
                    onPressed: onDelete,
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 26,
                      minHeight: 28,
                    ),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 17,
                      color: redColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoText extends StatelessWidget {
  final String label;
  final String value;
  final bool alignEnd;

  const _InfoText({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: label,
            style: TextStyle(
              color: greyColor,
              fontSize: 9,
            ),
          ),
          TextSpan(
            text: value,
            style: TextStyle(
              color: textColor,
              fontSize: 9,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: alignEnd ? TextAlign.end : TextAlign.start,
    );
  }
}