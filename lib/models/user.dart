/// User model class representing a user in the system
class User {
  final String id;
  final String name;
  final int age;
  final String photo;
  final String? blockedAt;

  User({
    required this.id,
    required this.name,
    required this.age,
    required this.photo,
    this.blockedAt,
  });

  /// Check if user is blocked
  bool get isBlocked => blockedAt != null;

  /// Create User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      age: json['age'] is int ? json['age'] : int.tryParse(json['age'].toString()) ?? 0,
      photo: json['photo']?.toString() ?? '',
      blockedAt: json['blockedAt']?.toString(),
    );
  }

  /// Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'photo': photo,
      'blockedAt': blockedAt,
    };
  }

  /// Create a copy of User with updated fields
  User copyWith({
    String? id,
    String? name,
    int? age,
    String? photo,
    String? blockedAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      photo: photo ?? this.photo,
      blockedAt: blockedAt ?? this.blockedAt,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, name: $name, age: $age, photo: $photo, blockedAt: $blockedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is User &&
        other.id == id &&
        other.name == name &&
        other.age == age &&
        other.photo == photo &&
        other.blockedAt == blockedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        age.hashCode ^
        photo.hashCode ^
        blockedAt.hashCode;
  }
}
