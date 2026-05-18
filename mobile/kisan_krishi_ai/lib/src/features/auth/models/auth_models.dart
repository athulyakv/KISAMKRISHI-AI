class UserAccount {
  final String id;
  final String? phone;
  final String? email;
  final String? name;
  final String? village;
  final String? district;
  final String? state;
  final String role;
  final double? landSizeAcres;
  final String? soilType;
  final String? cropType;
  final String preferredLanguage;
  final bool isVerified;
  final bool profileCompleted;

  UserAccount({
    required this.id,
    this.phone,
    this.email,
    this.name,
    this.village,
    this.district,
    this.state,
    this.role = 'farmer',
    this.landSizeAcres,
    this.soilType,
    this.cropType,
    this.preferredLanguage = 'ta',
    this.isVerified = false,
    this.profileCompleted = false,
  });

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'] as String,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      name: json['name'] as String?,
      village: json['village'] as String?,
      district: json['district'] as String?,
      state: json['state'] as String?,
      role: json['role'] as String? ?? 'farmer',
      landSizeAcres: (json['land_size_acres'] as num?)?.toDouble(),
      soilType: json['soil_type'] as String?,
      cropType: json['crop_type'] as String?,
      preferredLanguage: json['preferred_language'] as String? ?? 'ta',
      isVerified: json['is_verified'] as bool? ?? false,
      profileCompleted: json['profile_completed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'email': email,
      'name': name,
      'village': village,
      'district': district,
      'state': state,
      'role': role,
      'land_size_acres': landSizeAcres,
      'soil_type': soilType,
      'crop_type': cropType,
      'preferred_language': preferredLanguage,
      'is_verified': isVerified,
      'profile_completed': profileCompleted,
    };
  }

  UserAccount copyWith({
    String? name,
    String? village,
    String? district,
    String? state,
    double? landSizeAcres,
    String? soilType,
    String? cropType,
    String? preferredLanguage,
    bool? isVerified,
    bool? profileCompleted,
  }) {
    return UserAccount(
      id: id,
      phone: phone,
      email: email,
      name: name ?? this.name,
      village: village ?? this.village,
      district: district ?? this.district,
      state: state ?? this.state,
      role: role,
      landSizeAcres: landSizeAcres ?? this.landSizeAcres,
      soilType: soilType ?? this.soilType,
      cropType: cropType ?? this.cropType,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      isVerified: isVerified ?? this.isVerified,
      profileCompleted: profileCompleted ?? this.profileCompleted,
    );
  }
}
