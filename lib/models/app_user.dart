class AppUser {
  const AppUser({
    required this.fullName,
    required this.email,
    required this.password,
    required this.registeredAt,
  });

  final String fullName;
  final String email;
  final String password;
  final DateTime registeredAt;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      password: json['password'] as String? ?? '',
      registeredAt: DateTime.tryParse(json['registeredAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'password': password,
      'registeredAt': registeredAt.toIso8601String(),
    };
  }

  String get initials {
    final parts = fullName
        .split(' ')
        .where((part) => part.trim().isNotEmpty)
        .take(2)
        .toList();
    if (parts.isEmpty) {
      return 'U';
    }
    return parts.map((part) => part[0].toUpperCase()).join();
  }

  AppUser copyWith({
    String? fullName,
    String? email,
    String? password,
  }) {
    return AppUser(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      password: password ?? this.password,
      registeredAt: registeredAt,
    );
  }
}
