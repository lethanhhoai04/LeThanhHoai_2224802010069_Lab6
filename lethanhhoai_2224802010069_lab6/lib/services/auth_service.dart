import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/login_response.dart';
import '../models/user_model.dart';
import 'api_config.dart';

class AuthService {
  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final url = Uri.parse("${ApiConfig.baseUrl}/auth/register");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "fullName": fullName,
        "email":    email,
        "password": password,
      }),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) return null;
    return response.body;
  }

  Future<LoginResponse?> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse("${ApiConfig.baseUrl}/auth/login");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data          = jsonDecode(response.body);
      final loginResponse = LoginResponse.fromJson(data);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("token",    loginResponse.token);
      await prefs.setString("userId",   loginResponse.userId);
      await prefs.setString("fullName", loginResponse.fullName);
      await prefs.setString("email",    loginResponse.email);
      await prefs.setString("role",     loginResponse.role);

      return loginResponse;
    }

    return null;
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("role");
  }

  Future<String?> getFullName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("fullName");
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<List<UserModel>> getUsers() async {
    final token = await getToken();
    final url   = Uri.parse("${ApiConfig.baseUrl}/users");

    final response = await http.get(
      url,
      headers: {
        "Content-Type":  "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => UserModel.fromJson(e)).toList();
    } else {
      throw Exception("Cannot load users: ${response.body}");
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    required String email,
  }) async {
    final token = await getToken();
    final url   = Uri.parse("${ApiConfig.baseUrl}/users/profile");

    final response = await http.put(
      url,
      headers: {
        "Content-Type":  "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({"fullName": fullName, "email": email}),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      // Cập nhật lại SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("fullName", fullName);
      await prefs.setString("email",    email);
      return true;
    }
    return false;
  }

  Future<UserModel?> getProfile() async {
    final token = await getToken();
    final url   = Uri.parse("${ApiConfig.baseUrl}/users/profile");

    final response = await http.get(
      url,
      headers: {
        "Content-Type":  "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return UserModel.fromJson(data);
    }

    return null;
  }

  Future<bool> deleteUser(String id) async {
    final token = await getToken();
    final url   = Uri.parse("${ApiConfig.baseUrl}/users/$id");

    final response = await http.delete(
      url,
      headers: {
        "Content-Type":  "application/json",
        "Authorization": "Bearer $token",
      },
    );

    return response.statusCode == 200;
  }
}
