import 'package:equatable/equatable.dart';

/// A Sprinto user.
///
/// Pure domain: plain Dart with value equality and no serialization. The data
/// layer's `UserModel` extends this and owns the JSON, so a wire format never
/// reaches the presentation layer.
class User extends Equatable {
  const User({
    required this.id,
    required this.name,
    required this.email,
  });

  final String id;
  final String name;
  final String email;

  /// The user's initials, for the avatar (no image is provided by the API).
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  @override
  List<Object?> get props => <Object?>[id, name, email];
}
