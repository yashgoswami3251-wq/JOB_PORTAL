import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../references/reference.dart';
import '../services/firestore_service.dart';
import 'admin_profile.dart';
import 'detail_user.dart';
import 'edit_user.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final TextEditingController searchController = TextEditingController();

  int selectedFilter = 0;

  final List<Map<String, dynamic>> users = [];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredUsers {
    final String search = searchController.text.toLowerCase().trim();

    return users.where((user) {
      final bool matchesSearch =
          user['name'].toString().toLowerCase().contains(search) ||
              user['email'].toString().toLowerCase().contains(search);

      bool matchesFilter = true;

      if (selectedFilter == 1) {
        matchesFilter = user['status'] == 'Active';
      } else if (selectedFilter == 2) {
        matchesFilter = user['status'] == 'Inactive';
      }

      return matchesSearch && matchesFilter;
    }).toList();
  }

  void openUserDetails(Map<String, dynamic> user) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailUserPage(user: user),
      ),
    );
  }

  Color getStatusBackground(String status) {
    switch (status) {
      case 'Active':
        return const Color(0xFFDDF8E8);
      case 'Inactive':
        return const Color(0xFFFFDDDD);
      case 'Pending':
        return const Color(0xFFFFF1B8);
      default:
        return Colors.grey.shade200;
    }
  }

  Color getStatusTextColor(String status) {
    switch (status) {
      case 'Active':
        return const Color(0xFF1B9B54);
      case 'Inactive':
        return const Color(0xFFD93636);
      case 'Pending':
        return const Color(0xFF9A7900);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Manage Users',
          style: TextStyle(
            color: textColor,
            fontSize: fontSize,
            fontWeight: fontweight,
          ),
        ),
        actions: [
          Icon(
            Icons.notifications_none,
            color: greyColor,
            size: 23,
          ),
          const SizedBox(width: 10),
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
              width: 34,
              height: 34,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: avatarColor,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text(
                  'SA',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: borderColor),
              ),
              child: TextField(
                controller: searchController,
                onChanged: (_) {
                  setState(() {});
                },
                style: const TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'Search users...',
                  hintStyle: TextStyle(
                    fontSize: 12,
                    color: greyColor,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    size: 18,
                    color: greyColor,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F3F6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  buildFilterButton('All', 0),
                  buildFilterButton('Active', 1),
                  buildFilterButton('Inactive', 2),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: FirestoreService().streamAllUsers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final firestoreUsers = (snapshot.data ?? []).map((doc) {
                  final name = doc['fullName']?.toString() ?? doc['name']?.toString() ?? 'User';
                  final email = doc['email']?.toString() ?? '';
                  final rawRole = (doc['role'] ?? 'user').toString().toLowerCase();
                  final roleDisplay = rawRole == 'employer'
                      ? 'Employer'
                      : (rawRole == 'employee'
                          ? 'Employee'
                          : (rawRole == 'admin' ? 'Admin' : 'User'));
                  final status = doc['status']?.toString() ?? 'Active';
                  final phone = doc['phone']?.toString() ?? doc['mobile']?.toString() ?? '';
                  final location = doc['location']?.toString() ?? '';
                  final joinedDate = doc['registrationDate']?.toString() ?? 'Recent';
                  final bio = doc['bio']?.toString() ?? doc['aboutMe']?.toString() ?? '';
                  final words = name.trim().split(' ').where((w) => w.isNotEmpty).toList();
                  final initials = words.isNotEmpty
                      ? words.map((w) => w[0]).take(2).join('').toUpperCase()
                      : 'U';

                  return <String, dynamic>{
                    'id': doc['id'] ?? doc['uid'] ?? '',
                    'userId': doc['id'] ?? doc['uid'] ?? 'USR-001',
                    'initials': initials,
                    'name': name,
                    'email': email,
                    'role': roleDisplay,
                    'status': status,
                    'phone': phone,
                    'location': location,
                    'joinedDate': joinedDate,
                    'bio': bio,
                  };
                }).toList();

                final combined = firestoreUsers;

                final String search = searchController.text.toLowerCase().trim();
                final filtered = combined.where((user) {
                  final matchesSearch = user['name'].toString().toLowerCase().contains(search) ||
                      user['email'].toString().toLowerCase().contains(search);
                  if (!matchesSearch) return false;
                  if (selectedFilter == 1) return user['status'] == 'Active';
                  if (selectedFilter == 2) return user['status'] == 'Inactive';
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      'No users found',
                      style: TextStyle(
                        color: greyColor,
                        fontSize: 14,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final user = filtered[index];
                    return buildUserCard(user);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFilterButton(String title, int index) {
    final bool selected = selectedFilter == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFilter = index;
          });
        },
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 10,
                fontWeight:
                selected ? FontWeight.bold : FontWeight.normal,
                color: selected ? textColor : greyColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildUserCard(Map<String, dynamic> user) {
    final String status = user['status'];

    return GestureDetector(
      onTap: () {
        openUserDetails(user);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE6EBF3),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      user['initials'],
                      style: TextStyle(
                        color: textColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['name'],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user['email'],
                        style: TextStyle(
                          fontSize: 9,
                          color: greyColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: getStatusBackground(status),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: getStatusTextColor(status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Divider(height: 1, color: borderColor),
            const SizedBox(height: 7),
            Row(
              children: [
                Text(
                  'Role: ',
                  style: TextStyle(
                    fontSize: 9,
                    color: greyColor,
                  ),
                ),
                Text(
                  user['role'],
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditUserPage(user: user),
                      ),
                    ).then((_) {
                      if (mounted) setState(() {});
                    });
                  },
                  child: Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: primaryBlue,
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () {
                    showDeleteDialog(user);
                  },
                  child: const Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: Color(0xFFE53935),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void showDeleteDialog(Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Delete User',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Are you sure you want to delete ${user['name']}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                final id = user['id']?.toString();
                if (id != null && id.isNotEmpty) {
                  FirebaseFirestore.instance.collection('users').doc(id).delete();
                }
                setState(() {
                  users.remove(user);
                });

                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}