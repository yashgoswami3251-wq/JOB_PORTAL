import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:job_portal/Riverpod/profileprovider.dart';
import 'package:job_portal/User_side/register_page.dart';
import '../Admin_side/AdminHomePage.dart';
import '../Employe_side/homepage.dart';
import '../references/reference.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'forgot_password.dart';
import 'home_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "HireHub",
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String selectedRole = "User";

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController emailController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  bool hidePassword = true;
  bool keepSignedIn = false;
  bool isLoading = false;

  void changeRole(String role) {
    setState(() {
      selectedRole = role;
      emailController.clear();
      passwordController.clear();
      _formKey.currentState?.reset();
    });
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter your email";
    }

    final emailRegex =
    RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

    if (!emailRegex.hasMatch(value.trim())) {
      return "Please enter a valid email address";
    }

    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter your password";
    }

    return null;
  }

  Future<void> login() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    final email = emailController.text.trim();
    final password = passwordController.text;

    // Fast-path for demo accounts with real Firebase Auth credentials
    if (selectedRole == "User" && email == "marmik@gmail.com" && password == "123456") {
      try {
        final authService = AuthService();
        await authService.signInWithEmailPassword(email: email, password: password);
      } catch (_) {
        try {
          final authService = AuthService();
          await authService.registerWithEmailPassword(
            email: email,
            password: password,
            fullName: 'Marmik Goswami',
            role: 'user',
          );
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() => isLoading = false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
      return;
    } else if (selectedRole == "Employee" && email == "yash@gmail.com" && password == "123456") {
      try {
        final authService = AuthService();
        await authService.signInWithEmailPassword(email: email, password: password);
      } catch (_) {
        try {
          final authService = AuthService();
          await authService.registerWithEmailPassword(
            email: email,
            password: password,
            fullName: 'Yash Employer',
            role: 'employer',
          );
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() => isLoading = false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const EmployeeHomePage()),
      );
      return;
    } else if (selectedRole == "Admin" && email == "pritesh@gmail.com" && password == "123456") {
      try {
        final authService = AuthService();
        await authService.signInWithEmailPassword(email: email, password: password);
      } catch (_) {
        try {
          final authService = AuthService();
          await authService.registerWithEmailPassword(
            email: email,
            password: password,
            fullName: 'Admin Pritesh',
            role: 'admin',
          );
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() => isLoading = false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AdminDashboard()),
      );
      return;
    }

    // Real Firebase Authentication
    try {
      final authService = AuthService();
      final cred = await authService.signInWithEmailPassword(
        email: email,
        password: password,
      );

      final user = cred.user;
      if (user != null) {
        var profile = await authService.getUserProfile(user.uid);
        if (profile == null) {
          // Initialize active user doc if missing
          final canonicalRole = selectedRole.toLowerCase() == 'employee' ? 'employer' : selectedRole.toLowerCase();
          try {
            await FirestoreService().updateUserProfile(user.uid, {
              'uid': user.uid,
              'email': user.email ?? email,
              'fullName': user.displayName ?? (email.split('@').first),
              'role': canonicalRole,
              'status': 'Active',
            });
            profile = await authService.getUserProfile(user.uid);
          } catch (_) {}
        }
        if (profile != null && mounted) {
          try {
            ProviderScope.containerOf(context, listen: false)
                .read(profileProvider.notifier)
                .loadFromFirestore(profile);
          } catch (_) {}
        }
        final userRole = (profile?['role'] ?? selectedRole).toString().toLowerCase();

        if (!mounted) return;
        setState(() => isLoading = false);

        if (userRole == 'admin' || selectedRole == 'Admin') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const AdminDashboard()),
          );
        } else if (userRole == 'employer' || userRole == 'employee' || selectedRole == 'Employee') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const EmployeeHomePage()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomePage()),
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      String msg = "Login failed";
      if (e.code == 'user-not-found') {
        msg = "No user found for that email.";
      } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        msg = "Invalid password or email address.";
      } else if (e.code == 'invalid-email') {
        msg = "The email address is invalid.";
      } else if (e.code == 'user-disabled') {
        msg = "This user account has been disabled.";
      } else {
        msg = e.message ?? "Authentication failed.";
      }
      _showLoginError(msg);
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      _showLoginError("Error: ${e.toString()}");
    }
  }

  void _showLoginError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: navyColor,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 18,
                bottom: 22,
                left: 20,
                right: 20,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        width: 200,
                        height: 200,
                        alignment: Alignment.topCenter,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Explore trusted job opportunities and apply easily.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.white,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    20,
                    20,
                    20,
                    25,
                  ),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Welcome back",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Sign in as a $selectedRole",
                          style: const TextStyle(
                            fontSize: 17,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          width: double.infinity,
                          height: 50,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: lightGrey,
                            border: Border.all(color: borderColor),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              _roleButton(
                                title: "Admin",
                                selected: selectedRole == "Admin",
                                onTap: () => changeRole("Admin"),
                              ),
                              _roleButton(
                                title: "Employee",
                                selected: selectedRole == "Employee",
                                onTap: () => changeRole("Employee"),
                              ),
                              _roleButton(
                                title: "User",
                                selected: selectedRole == "User",
                                onTap: () => changeRole("User"),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 25),
                        const Text(
                          "Email Address",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: TextFormField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: const TextStyle(fontSize: 13),
                            validator: validateEmail,
                            decoration: InputDecoration(
                              hintText: _getEmailHint(),
                              hintStyle: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                              prefixIcon: const Icon(
                                Icons.email_outlined,
                                size: 19,
                                color: Colors.blueGrey,
                              ),
                              contentPadding:
                              const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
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
                                borderSide: BorderSide(
                                  color: blueColor,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 17),
                        const Text(
                          "Password",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: TextFormField(
                            controller: passwordController,
                            obscureText: hidePassword,
                            obscuringCharacter: "*",
                            style: const TextStyle(fontSize: 13),
                            validator: validatePassword,
                            decoration: InputDecoration(
                              hintText: "Enter your password",
                              hintStyle: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                              prefixIcon: const Icon(
                                Icons.lock_outline,
                                size: 19,
                                color: Colors.blueGrey,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  hidePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  size: 19,
                                  color: Colors.blueGrey,
                                ),
                                onPressed: () {
                                  setState(() {
                                    hidePassword = !hidePassword;
                                  });
                                },
                              ),
                              contentPadding:
                              const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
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
                                borderSide: BorderSide(
                                  color: blueColor,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            const SizedBox(width: 5),
                            const Spacer(),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                    const ChangePasswordPage(),
                                  ),
                                );
                              },
                              child: Text(
                                "Forgot Password?",
                                style: TextStyle(
                                  fontSize: 15,
                                  color: blueColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 17),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: blueColor,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: isLoading
                                ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : Text(
                              "Login as $selectedRole",
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                selectedRole == "User"
                                    ? "Don't have an account? "
                                    : selectedRole == "Employee"
                                    ? "Don't have an employee account? "
                                    : "Need admin access? ",
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Colors.grey,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  if (selectedRole == "User" || selectedRole == "Employee") {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => RegistrationPage(
                                          initialIsJobSeeker:
                                              selectedRole != "Employee",
                                        ),
                                      ),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          "$selectedRole registration is managed by Admin",
                                        ),
                                      ),
                                    );
                                  }
                                },
                                child: Text(
                                  "Register",
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: blueColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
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

  Widget _roleButton({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: selected ? blueColor : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 11,
                color: selected ? Colors.white : Colors.black54,
                fontWeight:
                selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getEmailHint() {
    if (selectedRole == "Admin") {
      return "Admin@gmail.com";
    }

    if (selectedRole == "Employee") {
      return "Employee@hirehub.com";
    }

    return "User@gmail.com";
  }
}
