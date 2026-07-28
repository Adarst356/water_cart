
/// @Created by Adarsh Tiwari on 6/18/2026

class UserData {
  final String id;
  final String email;
  final String? name;
  final String? mobile;


  UserData({
    required this.id,
    required this.email,
    this.name, this.mobile,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'].toString(),
      email: json['email'] ?? '',
      name: json['name'],
      mobile: json['mobile'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "email": email,
      "name": name,
      "mobile": mobile,
    };
  }
}