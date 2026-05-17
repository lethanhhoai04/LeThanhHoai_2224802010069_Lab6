import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  static const _green = Color(0xFF4CAF50);

  final authService     = AuthService();
  List<UserModel> users = [];
  bool isLoading        = true;
  String? role;

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  Future<void> loadUsers() async {
    try {
      role         = await authService.getRole();
      final result = await authService.getUsers();
      setState(() {
        users     = result;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi tải user: $e")),
      );
    }
  }

  Future<void> deleteUser(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title:   const Text("Xác nhận xóa"),
        content: const Text("Bạn có chắc muốn xóa user này không?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Hủy")),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Xóa", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final success = await authService.deleteUser(id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? "Xóa thành công" : "Xóa thất bại"),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
    if (success) loadUsers();
  }

  Color _roleColor(String role) {
    if (role == "Admin") return Colors.red.shade400;
    if (role == "Staff") return Colors.orange.shade400;
    return _green;
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == "Admin";

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("All Users",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: _green,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: _green))
          : users.isEmpty
              ? const Center(child: Text("Không có user nào"))
              : ListView.builder(
                  padding:   const EdgeInsets.all(12),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: _roleColor(user.role),
                          child: Text(
                            user.email.isNotEmpty
                                ? user.email[0].toUpperCase()
                                : "U",
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          user.email,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          user.role,
                          style: TextStyle(color: _roleColor(user.role)),
                        ),
                        trailing: isAdmin && user.role != "Admin"
                            ? IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.black54),
                                onPressed: () => deleteUser(user.id),
                              )
                            : null,
                      ),
                    );
                  },
                ),
    );
  }
}
