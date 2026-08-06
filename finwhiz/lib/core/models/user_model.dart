class UserModel {
  final int id;
  final String email;
  final String? fullName;
  final String? avatarUrl;
  final bool totpEnabled;
  final bool securityQuestionsSet;

  UserModel({
    required this.id,
    required this.email,
    this.fullName,
    this.avatarUrl,
    this.totpEnabled = false,
    this.securityQuestionsSet = false,
  });

  UserModel copyWith({bool? securityQuestionsSet}) {
    return UserModel(
      id: id,
      email: email,
      fullName: fullName,
      avatarUrl: avatarUrl,
      totpEnabled: totpEnabled,
      securityQuestionsSet: securityQuestionsSet ?? this.securityQuestionsSet,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      totpEnabled: json['totp_enabled'] as bool? ?? false,
      securityQuestionsSet: json['security_questions_set'] as bool? ?? false,
    );
  }
}
