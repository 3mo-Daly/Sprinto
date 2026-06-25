/// Centralized API paths, relative to `AppConfig.apiBaseUrl`.
///
/// Keeping them in one place means a backend route change touches a single
/// file, never a datasource.
abstract final class ApiEndpoints {
  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  // Projects
  static const String projects = '/projects';
  static String project(String id) => '/projects/$id';

  // Tasks
  static String tasksForProject(String projectId) =>
      '/projects/$projectId/tasks';
  static String task(String taskId) => '/tasks/$taskId';
}
