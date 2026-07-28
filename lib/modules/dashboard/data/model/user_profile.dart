/// @Created by Adarsh Tiwari on 6/22/2026
class UserProfile {
  final String fullName;
  final String email;
  final String mobile;
  final bool isPremium;

  UserProfile({
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.isPremium,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'] ?? '',
      isPremium: json['is_premium'] ?? false,
    );
  }
}