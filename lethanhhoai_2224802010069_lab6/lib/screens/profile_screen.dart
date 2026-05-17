import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _green = Color(0xFF4CAF50);

  final authService = AuthService();
  UserModel? user;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final result = await authService.getProfile();
    setState(() {
      user      = result;
      isLoading = false;
    });
  }

  // ── Dialog chỉnh sửa ──────────────────────────────────────
  Future<void> showEditDialog() async {
    final nameCtrl  = TextEditingController(text: user?.fullName ?? '');
    final emailCtrl = TextEditingController(text: user?.email    ?? '');
    bool saving     = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.edit, color: _green),
              SizedBox(width: 8),
              Text("Chỉnh sửa thông tin"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText:  "Họ và tên",
                  prefixIcon: const Icon(Icons.person_outline, color: _green),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _green, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller:   emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText:  "Email",
                  prefixIcon: const Icon(Icons.email_outlined, color: _green),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _green, width: 2),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: saving
                  ? null
                  : () async {
                      final name  = nameCtrl.text.trim();
                      final email = emailCtrl.text.trim();

                      if (name.isEmpty || email.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text("Vui lòng điền đầy đủ"),
                              backgroundColor: Colors.orange),
                        );
                        return;
                      }

                      setDialogState(() => saving = true);

                      try {
                        final ok = await authService.updateProfile(
                          fullName: name,
                          email:    email,
                        );

                        if (!context.mounted) return;
                        Navigator.pop(ctx);

                        if (ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("Cập nhật thành công"),
                                backgroundColor: Colors.green),
                          );
                          loadProfile(); // reload
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("Cập nhật thất bại"),
                                backgroundColor: Colors.red),
                          );
                        }
                      } catch (e) {
                        if (!context.mounted) return;
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text("Lỗi: $e"),
                              backgroundColor: Colors.red),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Text("Lưu"),
            ),
          ],
        ),
      ),
    );
  }

  // ── Info tile ─────────────────────────────────────────────
  Widget _infoTile(IconData icon, String title, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading:  Icon(icon, color: _green),
        title:    Text(title,
            style: const TextStyle(color: Colors.black54, fontSize: 13)),
        subtitle: Text(
          value.isEmpty ? "Chưa có dữ liệu" : value,
          style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize:   15,
              color:      Colors.black87),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Thông tin cá nhân",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: _green,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          if (!isLoading && user != null)
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.white),
              tooltip: "Chỉnh sửa",
              onPressed: showEditDialog,
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: _green))
          : user == null
              ? const Center(child: Text("Không tải được profile"))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: _green,
                        child: Text(
                          user!.fullName.isNotEmpty
                              ? user!.fullName[0].toUpperCase()
                              : "U",
                          style: const TextStyle(
                              fontSize:   36,
                              color:      Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        user!.fullName,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: _green.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          user!.role,
                          style: const TextStyle(
                              color: _green, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 24),
                      _infoTile(Icons.email_outlined, "Email", user!.email),
                      _infoTile(Icons.badge_outlined,  "Role",  user!.role),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: showEditDialog,
                          icon: const Icon(Icons.edit),
                          label: const Text("Chỉnh sửa thông tin",
                              style: TextStyle(fontSize: 15)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
