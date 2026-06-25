import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sprinto/core/error/exceptions.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/network/network_status.dart';
import 'package:sprinto/features/projects/data/datasources/project_local_datasource.dart';
import 'package:sprinto/features/projects/data/datasources/project_remote_datasource.dart';
import 'package:sprinto/features/projects/data/models/project_model.dart';
import 'package:sprinto/features/projects/data/repositories/project_repository_impl.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';

class _MockRemote extends Mock implements ProjectRemoteDataSource {}

class _MockLocal extends Mock implements ProjectLocalDataSource {}

void main() {
  final model = ProjectModel(
    id: 'p1',
    title: 'Cached',
    description: '',
    status: ProjectStatus.active,
    createdAt: DateTime(2024),
    taskCount: 0,
    doneCount: 0,
  );

  late _MockRemote remote;
  late _MockLocal local;
  late NetworkStatus networkStatus;

  setUpAll(() => registerFallbackValue(<ProjectModel>[]));

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    networkStatus = NetworkStatus();
  });

  ProjectRepositoryImpl build() => ProjectRepositoryImpl(
    remote: remote,
    local: local,
    networkStatus: networkStatus,
  );

  test('serves cached data and marks offline on a NetworkException', () async {
    when(remote.getProjects).thenThrow(const NetworkException());
    when(
      local.getCachedProjects,
    ).thenAnswer((_) async => <ProjectModel>[model]);

    final result = await build().getProjects();

    expect(result.isRight(), isTrue);
    result.match(
      (_) => fail('expected cached data'),
      (projects) => expect(projects, <Project>[model]),
    );
    expect(networkStatus.isOffline.value, isTrue);
  });

  test('returns NetworkFailure when offline with an empty cache', () async {
    when(remote.getProjects).thenThrow(const NetworkException());
    when(local.getCachedProjects).thenAnswer((_) async => <ProjectModel>[]);

    final result = await build().getProjects();

    expect(result.isLeft(), isTrue);
    result.match(
      (failure) => expect(failure, isA<NetworkFailure>()),
      (_) => fail('expected a failure'),
    );
  });

  test('caches and marks online on a successful read', () async {
    when(remote.getProjects).thenAnswer((_) async => <ProjectModel>[model]);
    when(() => local.cacheProjects(any())).thenAnswer((_) async {});
    networkStatus.markOffline();

    final result = await build().getProjects();

    expect(result.isRight(), isTrue);
    verify(() => local.cacheProjects(<ProjectModel>[model])).called(1);
    expect(networkStatus.isOffline.value, isFalse);
  });
}
