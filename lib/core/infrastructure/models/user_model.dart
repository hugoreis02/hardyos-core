import '../../domain/entities/user.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    this.authUserId,
  });

  final String id;
  final String name;
  final String email;
  final DateTime createdAt;
  final String? authUserId;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      authUserId: json['auth_user_id'] as String?,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'name': name,
      'email': email,
      if (authUserId != null) 'auth_user_id': authUserId,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'name': name,
      'email': email,
      if (authUserId != null) 'auth_user_id': authUserId,
    };
  }

  Map<String, dynamic> toAuthLinkJson() {
    return {'auth_user_id': authUserId};
  }

  User toEntity() {
    return User(
      id: id,
      name: name,
      email: email,
      createdAt: createdAt,
      authUserId: authUserId,
    );
  }

  static UserModel fromEntity(User entity) {
    return UserModel(
      id: entity.id,
      name: entity.name,
      email: entity.email,
      createdAt: entity.createdAt,
      authUserId: entity.authUserId,
    );
  }
}
