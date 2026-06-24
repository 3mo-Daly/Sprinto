import 'package:json_annotation/json_annotation.dart';
import 'package:sprinto/features/auth/data/models/user_model.dart';

part 'auth_response_model.g.dart';

/// The body returned by `/auth/login` and `/auth/register`.
///
/// Purely a transport object — it carries the rotated token pair and the user.
/// It never leaves the data layer: the repository caches the tokens and hands
/// the presentation layer the [UserModel] as a plain `User`.
@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
class AuthResponseModel {
  const AuthResponseModel({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseModelFromJson(json);

  final String accessToken;
  final String refreshToken;
  final UserModel user;
}
