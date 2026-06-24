/// Centralized route paths and names.
abstract final class RouteNames {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String profile = '/profile';

  /// Project details, pushed above the shell. `:id` is the project id.
  static const String projectDetails = '/project/:id';

  /// Builds a concrete project-details path for [id].
  static String projectDetailsPath(String id) => '/project/$id';
}
