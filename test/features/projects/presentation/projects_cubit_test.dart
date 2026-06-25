import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/core/widgets/async_state_view.dart';
import 'package:sprinto/features/projects/domain/entities/project.dart';
import 'package:sprinto/features/projects/domain/usecases/create_project.dart';
import 'package:sprinto/features/projects/domain/usecases/delete_project.dart';
import 'package:sprinto/features/projects/domain/usecases/get_projects.dart';
import 'package:sprinto/features/projects/domain/usecases/update_project.dart';
import 'package:sprinto/features/projects/presentation/cubit/projects_cubit.dart';

class _MockGetProjects extends Mock implements GetProjects {}

class _MockCreateProject extends Mock implements CreateProject {}

class _MockUpdateProject extends Mock implements UpdateProject {}

class _MockDeleteProject extends Mock implements DeleteProject {}

void main() {
  final project = Project(
    id: 'p1',
    title: 'Marketing site',
    description: 'Landing pages',
    status: ProjectStatus.active,
    createdAt: DateTime(2024),
    taskCount: 4,
    doneCount: 1,
  );

  late _MockGetProjects getProjects;
  late _MockCreateProject createProject;
  late _MockUpdateProject updateProject;
  late _MockDeleteProject deleteProject;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const CreateProjectParams(
        title: '',
        description: '',
        status: ProjectStatus.active,
      ),
    );
  });

  setUp(() {
    getProjects = _MockGetProjects();
    createProject = _MockCreateProject();
    updateProject = _MockUpdateProject();
    deleteProject = _MockDeleteProject();
  });

  ProjectsCubit build() => ProjectsCubit(
    getProjects: getProjects,
    createProject: createProject,
    updateProject: updateProject,
    deleteProject: deleteProject,
  );

  blocTest<ProjectsCubit, ProjectsState>(
    'load with data emits loading then success',
    setUp: () => when(() => getProjects(any())).thenAnswer(
      (_) async => Right<Failure, List<Project>>(<Project>[project]),
    ),
    build: build,
    act: (cubit) => cubit.loadProjects(),
    expect: () => <ProjectsState>[
      const ProjectsState(status: ProjectsStatus.loading),
      ProjectsState(
        status: ProjectsStatus.success,
        projects: <Project>[project],
      ),
    ],
    verify: (cubit) => expect(cubit.state.viewStatus, ViewStatus.success),
  );

  blocTest<ProjectsCubit, ProjectsState>(
    'load with no data resolves to the empty view-status',
    setUp: () => when(() => getProjects(any())).thenAnswer(
      (_) async => const Right<Failure, List<Project>>(<Project>[]),
    ),
    build: build,
    act: (cubit) => cubit.loadProjects(),
    verify: (cubit) => expect(cubit.state.viewStatus, ViewStatus.empty),
  );

  test('create prepends the new project and returns null on success', () async {
    when(() => createProject(any())).thenAnswer(
      (_) async => Right<Failure, Project>(project),
    );
    final cubit = build();

    final error = await cubit.createProject(
      title: 'Marketing site',
      description: 'Landing pages',
      status: ProjectStatus.active,
    );

    expect(error, isNull);
    expect(cubit.state.projects, <Project>[project]);
    expect(cubit.state.status, ProjectsStatus.success);
    await cubit.close();
  });

  test('create returns the error message on failure', () async {
    when(() => createProject(any())).thenAnswer(
      (_) async => const Left<Failure, Project>(ServerFailure('Boom')),
    );
    final cubit = build();

    final error = await cubit.createProject(
      title: 'x',
      description: '',
      status: ProjectStatus.active,
    );

    expect(error, 'Boom');
    expect(cubit.state.isMutating, isFalse);
    await cubit.close();
  });

  blocTest<ProjectsCubit, ProjectsState>(
    'delete removes the project on success',
    setUp: () => when(() => deleteProject('p1')).thenAnswer(
      (_) async => const Right<Failure, Unit>(unit),
    ),
    build: build,
    seed: () => ProjectsState(
      status: ProjectsStatus.success,
      projects: <Project>[project],
    ),
    act: (cubit) => cubit.deleteProject('p1'),
    expect: () => <ProjectsState>[
      const ProjectsState(status: ProjectsStatus.success),
    ],
  );
}
