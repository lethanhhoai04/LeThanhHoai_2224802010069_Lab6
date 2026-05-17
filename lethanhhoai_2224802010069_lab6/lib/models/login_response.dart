class LoginResponse {
  final String token;
  final String userId;
  final String fullName;
  final String email;
  final String role;

  LoginResponse({
    required this.token,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.role,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token:    json['token']?.toString()    ?? '',
      userId:   json['userId']?.toString()   ?? '',
      fullName: json['fullName']?.toString() ?? '',
      email:    json['email']?.toString()    ?? '',
      role:     json['role']?.toString()     ?? '',
    );
  }
}
