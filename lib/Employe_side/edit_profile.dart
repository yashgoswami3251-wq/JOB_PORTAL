import 'package:flutter/material.dart';
import '../references/reference.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic>? initialProfile;
  const EditProfilePage({super.key, this.initialProfile});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  late final TextEditingController recruiterNameController;
  late final TextEditingController emailController;
  late final TextEditingController mobileController;
  late final TextEditingController designationController;
  late final TextEditingController locationController;

  late final TextEditingController companyNameController;
  late final TextEditingController industryController;
  late final TextEditingController companySizeController;
  late final TextEditingController companyDescriptionController;
  late final TextEditingController websiteController;
  late final TextEditingController companyEmailController;
  late final TextEditingController companyPhoneController;
  late final TextEditingController companyAddressController;

  @override
  void initState() {
    super.initState();
    final p = widget.initialProfile;
    recruiterNameController = TextEditingController(
      text: p?['contactPerson']?.toString() ?? p?['fullName']?.toString() ?? '',
    );
    emailController = TextEditingController(
      text: p?['email']?.toString() ?? AuthService().currentUser?.email ?? '',
    );
    mobileController = TextEditingController(
      text: p?['phone']?.toString() ?? p?['mobile']?.toString() ?? '',
    );
    designationController = TextEditingController(
      text: p?['designation']?.toString() ?? '',
    );
    locationController = TextEditingController(
      text: p?['location']?.toString() ?? '',
    );

    companyNameController = TextEditingController(
      text: p?['companyName']?.toString() ?? p?['fullName']?.toString() ?? '',
    );
    industryController = TextEditingController(
      text: p?['industry']?.toString() ?? '',
    );
    companySizeController = TextEditingController(
      text: p?['companySize']?.toString() ?? '',
    );
    companyDescriptionController = TextEditingController(
      text: p?['aboutCompany']?.toString() ?? p?['bio']?.toString() ?? '',
    );
    websiteController = TextEditingController(
      text: p?['website']?.toString() ?? '',
    );
    companyEmailController = TextEditingController(
      text: p?['companyEmail']?.toString() ?? p?['email']?.toString() ?? '',
    );
    companyPhoneController = TextEditingController(
      text: p?['companyPhone']?.toString() ?? p?['phone']?.toString() ?? '',
    );
    companyAddressController = TextEditingController(
      text: p?['companyAddress']?.toString() ?? p?['location']?.toString() ?? '',
    );

    if (p == null) {
      _loadProfileAsync();
    }
  }

  Future<void> _loadProfileAsync() async {
    final uid = AuthService().currentUser?.uid;
    if (uid == null) return;
    final profile = await AuthService().getUserProfile(uid);
    if (profile != null && mounted) {
      setState(() {
        if (profile['contactPerson'] != null || profile['fullName'] != null) {
          recruiterNameController.text =
              profile['contactPerson']?.toString() ?? profile['fullName']?.toString() ?? '';
        }
        if (profile['email'] != null) emailController.text = profile['email']?.toString() ?? '';
        if (profile['phone'] != null || profile['mobile'] != null) {
          mobileController.text = profile['phone']?.toString() ?? profile['mobile']?.toString() ?? '';
        }
        if (profile['location'] != null) locationController.text = profile['location']?.toString() ?? '';
        if (profile['companyName'] != null) companyNameController.text = profile['companyName']?.toString() ?? '';
        if (profile['industry'] != null) industryController.text = profile['industry']?.toString() ?? '';
        if (profile['companySize'] != null) companySizeController.text = profile['companySize']?.toString() ?? '';
        if (profile['aboutCompany'] != null) {
          companyDescriptionController.text = profile['aboutCompany']?.toString() ?? '';
        }
        if (profile['website'] != null) websiteController.text = profile['website']?.toString() ?? '';
      });
    }
  }

  @override
  void dispose() {
    recruiterNameController.dispose();
    emailController.dispose();
    mobileController.dispose();
    designationController.dispose();
    locationController.dispose();

    companyNameController.dispose();
    industryController.dispose();
    companySizeController.dispose();
    companyDescriptionController.dispose();
    websiteController.dispose();
    companyEmailController.dispose();
    companyPhoneController.dispose();
    companyAddressController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(5, 8, 5, 20),
                  child: Column(
                    children: [
                      _buildRecruiterInformation(),
                      const SizedBox(height: 10),
                      _buildCompanyInformation(),
                      const SizedBox(height: 14),
                      _buildSaveButton(),
                      const SizedBox(height: 6),
                      _buildChangePasswordButton(),
                      const SizedBox(height: 5),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 7),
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
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 14,
                color: textColor,
              ),
            ),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: Text(
              'Edit Profile',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
          Container(
            height: 25,
            width: 25,
            decoration: BoxDecoration(
              color: avatarColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.settings_outlined,
              size: 15,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecruiterInformation() {
    return _buildSectionCard(
      title: 'Recruiter Information',
      child: Column(
        children: [
          _buildProfileAvatar(),
          const SizedBox(height: 8),
          _buildTextField(
            controller: recruiterNameController,
            label: 'Recruiter Name',
            validatorMessage: 'Please enter recruiter name',
          ),
          const SizedBox(height: 6),
          _buildTextField(
            controller: emailController,
            label: 'Email Address',
            keyboardType: TextInputType.emailAddress,
            validatorMessage: 'Please enter email address',
            emailValidation: true,
          ),
          const SizedBox(height: 6),
          _buildTextField(
            controller: mobileController,
            label: 'Mobile Number',
            keyboardType: TextInputType.phone,
            validatorMessage: 'Please enter mobile number',
          ),
          const SizedBox(height: 6),
          _buildTextField(
            controller: designationController,
            label: 'Designation',
            validatorMessage: 'Please enter designation',
          ),
          const SizedBox(height: 6),
          _buildTextField(
            controller: locationController,
            label: 'Location',
            validatorMessage: 'Please enter location',
          ),
        ],
      ),
    );
  }

  Widget _buildProfileAvatar() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: avatarColor,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Text(
            'PM',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        Positioned(
          right: -2,
          bottom: -1,
          child: Container(
            height: 15,
            width: 15,
            decoration: BoxDecoration(
              color: blueColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 1,
              ),
            ),
            child: const Icon(
              Icons.camera_alt,
              size: 8,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompanyInformation() {
    return _buildSectionCard(
      title: 'Company Information',
      child: Column(
        children: [
          _buildCompanyLogo(),
          const SizedBox(height: 8),
          _buildTextField(
            controller: companyNameController,
            label: 'Company Name',
            validatorMessage: 'Please enter company name',
          ),
          const SizedBox(height: 6),
          _buildTextField(
            controller: industryController,
            label: 'Industry',
            validatorMessage: 'Please enter industry',
          ),
          const SizedBox(height: 6),
          _buildTextField(
            controller: companySizeController,
            label: 'Company Size',
            validatorMessage: 'Please enter company size',
          ),
          const SizedBox(height: 6),
          _buildTextField(
            controller: companyDescriptionController,
            label: 'Company Description',
            maxLines: 4,
            validatorMessage: 'Please enter company description',
          ),
          const SizedBox(height: 6),
          _buildTextField(
            controller: websiteController,
            label: 'Website',
            keyboardType: TextInputType.url,
            validatorMessage: 'Please enter website',
          ),
          const SizedBox(height: 6),
          _buildTextField(
            controller: companyEmailController,
            label: 'Company Email',
            keyboardType: TextInputType.emailAddress,
            validatorMessage: 'Please enter company email',
            emailValidation: true,
          ),
          const SizedBox(height: 6),
          _buildTextField(
            controller: companyPhoneController,
            label: 'Company Phone',
            keyboardType: TextInputType.phone,
            validatorMessage: 'Please enter company phone',
          ),
          const SizedBox(height: 6),
          _buildTextField(
            controller: companyAddressController,
            label: 'Company Address',
            maxLines: 2,
            validatorMessage: 'Please enter company address',
          ),
        ],
      ),
    );
  }

  Widget _buildCompanyLogo() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: navyColor,
            borderRadius: BorderRadius.circular(5),
          ),
          alignment: Alignment.center,
          child: const Text(
            'TS',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        Positioned(
          right: -2,
          bottom: -2,
          child: Container(
            height: 15,
            width: 15,
            decoration: BoxDecoration(
              color: blueColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 1,
              ),
            ),
            child: const Icon(
              Icons.camera_alt,
              size: 8,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: borderColor,
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 7),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String validatorMessage,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool emailValidation = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: 1,
            bottom: 3,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 7.5,
              color: greyColor,
            ),
          ),
        ),
        SizedBox(
          height: maxLines > 1 ? null : 27,
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: TextStyle(
              fontSize: 7.5,
              color: textColor,
            ),
            cursorColor: blueColor,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return validatorMessage;
              }

              if (emailValidation &&
                  !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                      .hasMatch(value.trim())) {
                return 'Please enter a valid email address';
              }

              return null;
            },
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 7,
                vertical: 6,
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: BorderSide(
                  color: borderColor,
                  width: 0.7,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: BorderSide(
                  color: borderColor,
                  width: 0.7,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: BorderSide(
                  color: blueColor,
                  width: 1,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: BorderSide(
                  color: redColor,
                  width: 0.8,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: BorderSide(
                  color: redColor,
                  width: 1,
                ),
              ),
              errorStyle: TextStyle(
                fontSize: 7,
                color: redColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 31,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _saveProfile,
        style: ElevatedButton.styleFrom(
          backgroundColor: bottomColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 14,
                width: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Text(
                'Save Changes',
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w500,
                ),
              ),
      ),
    );
  }

  Widget _buildChangePasswordButton() {
    return TextButton(
      onPressed: _changePassword,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 2,
        ),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        'Change Password',
        style: TextStyle(
          fontSize: 7.5,
          fontWeight: FontWeight.w500,
          color: blueColor,
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: bottomColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(5),
          topRight: Radius.circular(5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            icon: Icons.home_outlined,
            label: 'Dashboard',
            selected: false,
          ),
          _buildNavItem(
            icon: Icons.add_circle_outline,
            label: 'Post Job',
            selected: false,
          ),
          _buildNavItem(
            icon: Icons.business_center_outlined,
            label: 'My Jobs',
            selected: false,
          ),
          _buildNavItem(
            icon: Icons.people_outline,
            label: 'Applications',
            selected: false,
          ),
          _buildNavItem(
            icon: Icons.person_outline,
            label: 'Profile',
            selected: true,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool selected,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
        },
        child: Container(
          margin: const EdgeInsets.symmetric(
            horizontal: 2,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: selected ? avatarColor : Colors.transparent,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: Colors.white,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 5.5,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();

    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final uid = AuthService().currentUser?.uid;
        if (uid != null) {
          String website = websiteController.text.trim();
          if (website.isNotEmpty &&
              !website.startsWith('http://') &&
              !website.startsWith('https://')) {
            website = 'https://$website';
          }

          final updatedData = <String, dynamic>{
            'companyName': companyNameController.text.trim(),
            'contactPerson': recruiterNameController.text.trim(),
            'fullName': recruiterNameController.text.trim().isNotEmpty
                ? recruiterNameController.text.trim()
                : companyNameController.text.trim(),
            'email': emailController.text.trim(),
            'phone': mobileController.text.trim(),
            'mobile': mobileController.text.trim(),
            'location': locationController.text.trim(),
            'industry': industryController.text.trim(),
            'companySize': companySizeController.text.trim(),
            'aboutCompany': companyDescriptionController.text.trim(),
            'website': website,
            'role': 'employer',
            'status': 'Active',
          };

          await FirestoreService().updateUserProfile(uid, updatedData);
        }

        if (!mounted) return;
        setState(() => _isLoading = false);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Profile updated successfully in Firestore',
              style: TextStyle(fontSize: 12),
            ),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );

        Navigator.pop(context);
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update profile: $e'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _changePassword() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: backgroundColor,
          title: Text(
            'Change Password',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          content: const Text(
            'Password change functionality can be added here.',
            style: TextStyle(fontSize: 12),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Close',
                style: TextStyle(color: blueColor),
              ),
            ),
          ],
        );
      },
    );
  }
}