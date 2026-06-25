import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprinto/core/network/auth_event_bus.dart';
import 'package:sprinto/core/network/dio_client.dart';
import 'package:sprinto/core/network/network_status.dart';
import 'package:sprinto/core/network/token_provider.dart';
import 'package:sprinto/core/router/app_router.dart';
import 'package:sprinto/core/storage/secure_storage_service.dart';
import 'package:sprinto/core/theme/cubit/theme_cubit.dart';
import 'package:sprinto/features/auth/data/auth_token_provider.dart';
import 'package:sprinto/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:sprinto/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:sprinto/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:sprinto/features/auth/domain/repositories/auth_repository.dart';
import 'package:sprinto/features/auth/domain/usecases/check_auth_status.dart';
import 'package:sprinto/features/auth/domain/usecases/get_current_user.dart';
import 'package:sprinto/features/auth/domain/usecases/login.dart';
import 'package:sprinto/features/auth/domain/usecases/logout.dart';
import 'package:sprinto/features/auth/domain/usecases/register.dart';
import 'package:sprinto/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:sprinto/features/projects/data/datasources/project_local_datasource.dart';
import 'package:sprinto/features/projects/data/datasources/project_remote_datasource.dart';
import 'package:sprinto/features/projects/data/repositories/project_repository_impl.dart';
import 'package:sprinto/features/projects/domain/repositories/project_repository.dart';
import 'package:sprinto/features/projects/domain/usecases/create_project.dart';
import 'package:sprinto/features/projects/domain/usecases/delete_project.dart';
import 'package:sprinto/features/projects/domain/usecases/get_projects.dart';
import 'package:sprinto/features/projects/domain/usecases/update_project.dart';
import 'package:sprinto/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:sprinto/features/tasks/data/datasources/task_local_datasource.dart';
import 'package:sprinto/features/tasks/data/datasources/task_remote_datasource.dart';
import 'package:sprinto/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:sprinto/features/tasks/domain/repositories/task_repository.dart';
import 'package:sprinto/features/tasks/domain/usecases/add_task.dart';
import 'package:sprinto/features/tasks/domain/usecases/delete_task.dart';
import 'package:sprinto/features/tasks/domain/usecases/edit_task.dart';
import 'package:sprinto/features/tasks/domain/usecases/get_tasks_for_project.dart';
import 'package:sprinto/features/tasks/domain/usecases/update_task_status.dart';
import 'package:sprinto/features/tasks/presentation/cubit/tasks_cubit.dart';

/// The service locator.
final GetIt getIt = GetIt.instance;

/// Wires the object graph.
///
/// Repositories, datasources, and use cases are lazy singletons; the global
/// [AuthCubit] and [ThemeCubit] are singletons because they live for the whole
/// app (the router reads auth state, and theme drives `MaterialApp`).
/// Route-scoped Cubits (projects, tasks) are registered as factories in their
/// own feature phases.
Future<void> configureDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  // Hive read-through cache: one box per cached resource, raw-JSON values.
  await Hive.initFlutter();
  final projectsBox = await Hive.openBox<String>('projects_cache');
  final tasksBox = await Hive.openBox<String>('tasks_cache');

  getIt
    // ---- External singletons ----
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerLazySingleton<FlutterSecureStorage>(FlutterSecureStorage.new)
    // ---- Core ----
    ..registerLazySingleton<SecureStorageService>(
      () => SecureStorageService(getIt()),
    )
    ..registerLazySingleton<AuthEventBus>(AuthEventBus.new)
    ..registerLazySingleton<NetworkStatus>(NetworkStatus.new)
    // ---- Auth data layer ----
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(getIt()),
    )
    // The network layer depends on this abstraction, never the auth feature.
    ..registerLazySingleton<TokenProvider>(() => AuthTokenProvider(getIt()))
    // ---- Network (needs TokenProvider + AuthEventBus) ----
    ..registerLazySingleton<DioClient>(
      () => DioClient(tokenProvider: getIt(), authEventBus: getIt()),
    )
    ..registerLazySingleton<Dio>(() => getIt<DioClient>().dio)
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remote: getIt(), local: getIt()),
    )
    // ---- Auth use cases ----
    ..registerLazySingleton(() => Login(getIt()))
    ..registerLazySingleton(() => Register(getIt()))
    ..registerLazySingleton(() => Logout(getIt()))
    ..registerLazySingleton(() => GetCurrentUser(getIt()))
    ..registerLazySingleton(() => CheckAuthStatus(getIt()))
    // ---- Projects feature ----
    ..registerLazySingleton<ProjectRemoteDataSource>(
      () => ProjectRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<ProjectLocalDataSource>(
      () => ProjectLocalDataSourceImpl(projectsBox),
    )
    ..registerLazySingleton<ProjectRepository>(
      () => ProjectRepositoryImpl(
        remote: getIt(),
        local: getIt(),
        networkStatus: getIt(),
      ),
    )
    ..registerLazySingleton(() => GetProjects(getIt()))
    ..registerLazySingleton(() => CreateProject(getIt()))
    ..registerLazySingleton(() => UpdateProject(getIt()))
    ..registerLazySingleton(() => DeleteProject(getIt()))
    // Route-scoped, so a factory: a fresh cubit per Home route visit.
    ..registerFactory(
      () => ProjectsCubit(
        getProjects: getIt(),
        createProject: getIt(),
        updateProject: getIt(),
        deleteProject: getIt(),
      ),
    )
    // ---- Tasks feature ----
    ..registerLazySingleton<TaskRemoteDataSource>(
      () => TaskRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<TaskLocalDataSource>(
      () => TaskLocalDataSourceImpl(tasksBox),
    )
    ..registerLazySingleton<TaskRepository>(
      () => TaskRepositoryImpl(
        remote: getIt(),
        local: getIt(),
        networkStatus: getIt(),
      ),
    )
    ..registerLazySingleton(() => GetTasksForProject(getIt()))
    ..registerLazySingleton(() => AddTask(getIt()))
    ..registerLazySingleton(() => UpdateTaskStatus(getIt()))
    ..registerLazySingleton(() => EditTask(getIt()))
    ..registerLazySingleton(() => DeleteTask(getIt()))
    // Route-scoped with the project id passed in at the details route.
    ..registerFactoryParam<TasksCubit, String, void>(
      (projectId, _) => TasksCubit(
        getTasks: getIt(),
        addTask: getIt(),
        updateTaskStatus: getIt(),
        editTask: getIt(),
        deleteTask: getIt(),
        projectId: projectId,
      ),
    )
    // ---- Global Cubits (singletons because they live for the whole app) ----
    ..registerLazySingleton<AuthCubit>(
      () => AuthCubit(
        login: getIt(),
        register: getIt(),
        logout: getIt(),
        getCurrentUser: getIt(),
        checkAuthStatus: getIt(),
        authEventBus: getIt(),
      ),
    )
    ..registerLazySingleton<ThemeCubit>(() => ThemeCubit(getIt()))
    // ---- Router (reads the global AuthCubit) ----
    ..registerLazySingleton<AppRouter>(() => AppRouter(getIt()));
}
