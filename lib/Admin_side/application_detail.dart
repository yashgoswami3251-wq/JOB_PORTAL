import 'package:flutter/material.dart';
import '../references/reference.dart';
import '../services/firestore_service.dart';

class ApplicationDetail extends StatefulWidget {
  final Map<String, dynamic> appData;

  const ApplicationDetail({Key? key, required this.appData}) : super(key: key);

  @override
  State<ApplicationDetail> createState() => _ApplicationDetailState();
}

class _ApplicationDetailState extends State<ApplicationDetail> {
  late String currentStatus;
  bool isUpdating = false;

  @override
  void initState() {
    super.initState();
    currentStatus = widget.appData['status']?.toString() ?? 'Pending';
  }

  Color _getStatusBg(String status) {
    switch (status.toLowerCase()) {
      case 'applied':
      case 'pending':
        return const Color(0xFFFEF9C3);
      case 'reviewed':
        return const Color(0xFFEFF5FF);
      case 'shortlisted':
        return const Color(0xFFF3EEFF);
      case 'interview scheduled':
        return const Color(0xFFDDF8E8);
      case 'rejected':
        return const Color(0xFFFEE2E2);
      default:
        return const Color(0xFFFEF9C3);
    }
  }

  Color _getStatusFg(String status) {
    switch (status.toLowerCase()) {
      case 'applied':
      case 'pending':
        return const Color(0xFFCA8A04);
      case 'reviewed':
        return const Color(0xFF2563EB);
      case 'shortlisted':
        return const Color(0xFF7C3AED);
      case 'interview scheduled':
        return const Color(0xFF168348);
      case 'rejected':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFFCA8A04);
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    final appId = widget.appData['id']?.toString() ?? '';
    if (appId.isEmpty) return;

    setState(() => isUpdating = true);
    try {
      await FirestoreService().updateApplicationStatus(appId, newStatus);
      if (!mounted) return;
      setState(() {
        currentStatus = newStatus;
        widget.appData['status'] = newStatus;
        isUpdating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status updated to $newStatus'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => isUpdating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _confirmReject() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Applicant'),
        content: Text(
          'Are you sure you want to reject ${widget.appData['name'] ?? widget.appData['fullName'] ?? 'this applicant'}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: redColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _updateStatus('Rejected');
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  void _showResumeDialog() {
    final name = widget.appData['name'] ?? widget.appData['fullName'] ?? 'Applicant';
    final resumeName = widget.appData['resumeName'] ?? widget.appData['resume'] ?? 'Resume.pdf';
    final email = widget.appData['email'] ?? widget.appData['applicantEmail'] ?? 'Not specified';
    final phone = widget.appData['phone'] ?? widget.appData['applicantPhone'] ?? 'Not specified';
    final exp = widget.appData['experience'] ?? 'Not specified';
    final skills = widget.appData['skills'] ?? widget.appData['skillList'] ?? 'Not specified';
    final cover = widget.appData['coverLetter']?.toString() ?? '';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(Icons.description, color: blueColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$name - Resume',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: chipColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Icon(Icons.picture_as_pdf, color: redColor, size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(resumeName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textColor)),
                          const Text('PDF Document • 1.2 MB', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text('Contact Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: navyColor)),
              const SizedBox(height: 4),
              Text('Email: $email', style: TextStyle(fontSize: 12, color: textColor)),
              Text('Phone: $phone', style: TextStyle(fontSize: 12, color: textColor)),
              const SizedBox(height: 12),
              Text('Experience', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: navyColor)),
              const SizedBox(height: 4),
              Text(exp.toString(), style: TextStyle(fontSize: 12, color: textColor)),
              const SizedBox(height: 12),
              Text('Skills', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: navyColor)),
              const SizedBox(height: 4),
              Text(skills.toString(), style: TextStyle(fontSize: 12, color: textColor)),
              if (cover.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('Cover Letter', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: navyColor)),
                const SizedBox(height: 4),
                Text(cover, style: TextStyle(fontSize: 12, color: textColor)),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: blueColor,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.download, size: 16),
            label: const Text('Download'),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Downloading $resumeName...'),
                  backgroundColor: blueColor,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.appData['name'] ?? widget.appData['fullName'] ?? 'Applicant';
    final role = widget.appData['role'] ?? widget.appData['jobTitle'] ?? widget.appData['title'] ?? 'Senior React Developer';
    final email = widget.appData['email'] ?? widget.appData['applicantEmail'] ?? 'Not specified';
    final phone = widget.appData['phone'] ?? widget.appData['applicantPhone'] ?? 'Not specified';
    final initials = widget.appData['initials'] ?? (name.isNotEmpty ? name[0].toUpperCase() : 'AP');
    final resumeName = widget.appData['resumeName'] ?? widget.appData['resume'] ?? 'Resume.pdf';
    final resumeSize = widget.appData['resumeSize'] ?? 'PDF • 1.2 MB';

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: navyColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Application Details',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: fontweight,
            color: navyColor,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_outlined, color: navyColor),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              radius: profileSize / 2,
              backgroundColor: avatarColor,
              child: const Text(
                'SA',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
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
                        radius: 28,
                        backgroundColor: avatarColor,
                        child: Text(
                          initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            RichText(
                              text: TextSpan(
                                text: 'Applied for: ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: greyColor,
                                ),
                                children: [
                                  TextSpan(
                                    text: role,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusBg(currentStatus),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          currentStatus,
                          style: TextStyle(
                            color: _getStatusFg(currentStatus),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Divider(color: borderColor, height: 1),
                  ),
                  Text(
                    'EMAIL ADDRESS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: greyColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'PHONE NUMBER',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: greyColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    phone,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Submitted Documents',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: _showResumeDialog,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: chipColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.insert_drive_file,
                            color: blueColor,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  resumeName,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  resumeSize,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: greyColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            onPressed: _showResumeDialog,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: blueColor,
                              side: BorderSide(color: blueColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                            ),
                            child: const Text('View / Download'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (isUpdating)
              const Center(child: CircularProgressIndicator())
            else ...[
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => _updateStatus('Shortlisted'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: greenColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Shortlist Applicant',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => _updateStatus('Interview Scheduled'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blueColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Schedule Interview',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => _updateStatus('Reviewed'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Mark as Reviewed',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: _confirmReject,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: redColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Reject Applicant',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: redColor,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
