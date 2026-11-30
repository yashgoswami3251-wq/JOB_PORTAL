import 'package:flutter/material.dart';
import '../references/reference.dart';
import 'apply_job_page.dart';

class JobDetailsPage extends StatefulWidget {
  final Map<String, dynamic> job;
  final VoidCallback onApply;

  const JobDetailsPage({
    super.key,
    required this.job,
    required this.onApply,
  });

  @override
  State<JobDetailsPage> createState() => _JobDetailsPageState();
}

class _JobDetailsPageState extends State<JobDetailsPage> {
  bool isSaved = false;

  Future<void> _openApplyPage() async {
    final bool? applicationSubmitted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ApplyJobPage(
          job: widget.job,
        ),
      ),
    );

    if (applicationSubmitted == true && mounted) {
      _applyJob();
    }
  }

  void _applyJob() {
    widget.onApply();
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;

    final title = (job["title"] ?? "Untitled Job").toString();
    final company = (job["company"] ?? "Company").toString();
    final location = (job["location"] ?? "Not specified").toString();
    final salary = (job["salary"] ?? "Competitive").toString();
    final type = (job["type"] ?? job["jobType"] ?? "Full Time").toString();
    final experience = (job["experience"] ?? "1-3 Years").toString();
    final postedDate = (job["postedDate"] ?? job["posted"] ?? "Recent").toString();
    final description = (job["description"] ?? "No description provided.").toString();

    final shortName = (job["shortName"] ??
        (company.trim().isNotEmpty
            ? company.trim().substring(0, company.trim().length > 3 ? 3 : company.trim().length).toUpperCase()
            : "JOB"))
        .toString();

    final companyBg = job["companyBackground"] is Color
        ? (job["companyBackground"] as Color)
        : const Color(0xFFE8F1FF);

    final companyColor = job["companyColor"] is Color
        ? (job["companyColor"] as Color)
        : blueColor;

    List<String> responsibilitiesList = [];
    if (job["responsibilities"] is List) {
      responsibilitiesList = (job["responsibilities"] as List)
          .map((e) => e.toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } else if (job["responsibilities"] != null &&
        job["responsibilities"].toString().trim().isNotEmpty) {
      responsibilitiesList = job["responsibilities"]
          .toString()
          .split(RegExp(r'[\n•]+'))
          .map((e) => e.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    List<String> requirementsList = [];
    if (job["requirements"] is List) {
      requirementsList = (job["requirements"] as List)
          .map((e) => e.toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } else if (job["requirements"] != null &&
        job["requirements"].toString().trim().isNotEmpty) {
      requirementsList = job["requirements"]
          .toString()
          .split(RegExp(r'[\n•,]+'))
          .map((e) => e.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 68,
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
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Row(
                      children: [
                        Icon(
                          Icons.arrow_back,
                          color: blueColor,
                          size: 22,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          "Back",
                          style: TextStyle(
                            color: blueColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: Color(0xFF3D687A),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        shortName.isNotEmpty ? shortName.substring(0, 1) : "J",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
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
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 35),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: borderColor,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: companyBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                shortName,
                                style: TextStyle(
                                  color: companyColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF17233B),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  "$company • $location",
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Color(0xFF7B808A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _openApplyPage,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: blueColor,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                ),
                                child: const Text(
                                  "Apply Now",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: OutlinedButton(
                                onPressed: () {
                                  setState(() {
                                    isSaved = !isSaved;
                                  });
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: navyColor,
                                  side: const BorderSide(
                                    color: Color(0xFFDDE1E7),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      isSaved
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                      size: 19,
                                      color: isSaved ? blueColor : const Color(0xFF687386),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isSaved ? "Saved" : "Save Job",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: isSaved ? blueColor : const Color(0xFF687386),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Divider(
                        color: borderColor,
                        height: 1,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: _infoItem(
                              title: "Salary",
                              value: salary,
                            ),
                          ),
                          Expanded(
                            child: _infoItem(
                              title: "Job Type",
                              value: type,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _infoItem(
                              title: "Experience",
                              value: experience,
                            ),
                          ),
                          Expanded(
                            child: _infoItem(
                              title: "Posted Date",
                              value: postedDate,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Divider(
                        color: borderColor,
                        height: 1,
                      ),
                      const SizedBox(height: 25),
                      _sectionTitle("Job Description"),
                      const SizedBox(height: 10),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: Color(0xFF17233B),
                        ),
                      ),
                      if (responsibilitiesList.isNotEmpty) ...[
                        const SizedBox(height: 25),
                        _sectionTitle("Key Responsibilities"),
                        const SizedBox(height: 10),
                        ...List.generate(
                          responsibilitiesList.length,
                          (index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                "• ${responsibilitiesList[index]}",
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.45,
                                  color: Color(0xFF17233B),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                      if (requirementsList.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        _sectionTitle("Job Requirements"),
                        const SizedBox(height: 10),
                        ...List.generate(
                          requirementsList.length,
                          (index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                "• ${requirementsList[index]}",
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.45,
                                  color: Color(0xFF17233B),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                      const SizedBox(height: 25),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _openApplyPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: blueColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "Apply Now",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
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

  Widget _infoItem({
    required String title,
    required String? value,
  }) {
    final displayValue = (value == null || value.trim().isEmpty) ? "Not specified" : value.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF7B808A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          displayValue,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF17233B),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: Color(0xFF17233B),
      ),
    );
  }
}
