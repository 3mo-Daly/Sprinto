import 'package:json_annotation/json_annotation.dart';
import 'package:sprinto/features/auth/domain/entities/user.dart';

part 'user_model.g.dart';

/// Data-layer [User]. Extends the entity and owns the JSON, so the domain stays
/// serialization-free. `toJson` also serves the local cache.
@JsonSerializable()
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  /// Lifts a domain [User] into a model so it can be cached.
  factory UserModel.fromEntity(User user) => UserModel(
    id: user.id,
    name: user.name,
    email: user.email,
  );

  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}
