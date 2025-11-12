class UserModel {
  final int? id;
  final int? userid;
  final String? username;
  final String? name;
  final String? fullname;
  final String? email;
  final String? userType;
  final String? role;

  UserModel({
    this.id,
    this.userid,
    this.username,
    this.name,
    this.fullname,
    this.email,
    this.userType,
    this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      userid: json['userid'],
      username: json['username'],
      name: json['name'] ?? json['nama_lengkap'],
      fullname: json['fullname'],
      email: json['email'],
      userType: json['user_type'] ?? json['type'],
      role: json['role'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userid': userid,
      'username': username,
      'name': name,
      'fullname': fullname,
      'email': email,
      'user_type': userType,
      'role': role,
    };
  }

  // Helper getter untuk display name
  String get displayName {
    if (fullname != null && fullname!.isNotEmpty) return fullname!;
    if (name != null && name!.isNotEmpty) return name!;
    if (username != null && username!.isNotEmpty) return username!;
    return 'User';
  }

  // Helper getter untuk user role
  String get userRole {
    return role ?? userType ?? 'peternak';
  }

  // Check if user is kelompok
  bool get isKelompok {
    return userRole.toLowerCase() == 'kelompok';
  }

  // Check if user is peternak
  bool get isPeternak {
    return userRole.toLowerCase() == 'peternak';
  }
}