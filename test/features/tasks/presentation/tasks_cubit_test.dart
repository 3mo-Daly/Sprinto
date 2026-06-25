import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide Task;
import 'package:mocktail/mocktail.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/features/tasks/domain/entities/task.dart';
import 'package:sprinto/features/tasks/domain/usecases/add_task.dart';
import 'package:sprinto/features/tasks/domain/usecases/delete_task.dart';
import 'package:sprinto/features/tasks/domain/usecases/edit_task.dart';
import 'package:sprinto/features/tasks/domain/usecases/get_tasks_for_project.dart';
import 'package:sprinto/features/tasks/domain/usecases/update_task_status.dart';
import 'package:sprinto/features/tasks/presentation/cubit/tasks_cubit.dart';

class _MockGetTasks extends Mock implements GetTasksForProject {}

class _MockAddTask extends Mock implements AddTask {}

class _MockUpdateStatus extends Mock implements UpdateTaskStatus {}

class _MockEditTask extends Mock implements EditTask {}

class _MockDeleteTask extends Mock implements DeleteTask {}

void main() {
  final task = Task(
    id: 't1',
    projectId: 'p1',
    title: 'Wire push notifications',
    status: TaskStatus.pending,
    priority: TaskPriority.medium,
    createdAt: DateTime(2024),
  );
  final taskDone = task.copyWith(status: TaskStatus.done);
  final newTask = Task(
    id: 't2',
    projectId: 'p1',
    title: 'New',
    status: TaskStatus.pending,
    priority: TaskPriority.high,
    createdAt: DateTime(2024),
  );

  late _MockGetTasks getTasks;
  late _MockAddTask addTask;
  late _MockUpdateStatus updateStatus;
  late _MockEditTask editTask;
  late _MockDeleteTask deleteTask;

  setUpAll(() {
    registerFallbackValue(
      const UpdateTaskStatusParams(taskId: '', status: TaskStatus.pending),
    );
    registerFallbackValue(
      const AddTaskParams(
        projectId: '',
        title: '',
        priority: TaskPriority.medium,
      ),
    );
  });

  setUp(() {
    getTasks = _MockGetTasks();
    addTask = _MockAddTask();
    updateStatus = _MockUpdateStatus();
    editTask = _MockEditTask();
    deleteTask = _MockDeleteTask();
  });

  TasksCubit build() => TasksCubit(
    getTasks: getTasks,
    addTask: addTask,
    updateTaskStatus: updateStatus,
    editTask: editTask,
    deleteTask: deleteTask,
    projectId: 'p1',
  );

  blocTest<TasksCubit, TasksState>(
    'mark-done flips instantly and is confirmed by the server',
    setUp: () => when(() => updateStatus(any())).thenAnswer(
      (_) async => Right<Failure, Task>(taskDone),
    ),
    build: build,
    seed: () => TasksState(status: TasksStatus.success, tasks: <Task>[task]),
    act: (cubit) => cubit.toggleDone(task),
    expect: () => <TasksState>[
      TasksState(status: TasksStatus.success, tasks: <Task>[taskDone]),
    ],
    verify: (_) => verify(() => updateStatus(any())).called(1),
  );

  blocTest<TasksCubit, TasksState>(
    'status-change failure rolls back and sets transientError',
    setUp: () => when(() => updateStatus(any())).thenAnswer(
      (_) async => const Left<Failure, Task>(NetworkFailure('Offline')),
    ),
    build: build,
    seed: () => TasksState(status: TasksStatus.success, tasks: <Task>[task]),
    act: (cubit) => cubit.toggleDone(task),
    expect: () => <TasksState>[
      TasksState(status: TasksStatus.success, tasks: <Task>[taskDone]),
      TasksState(
        status: TasksStatus.success,
        tasks: <Task>[task],
        transientError: 'Offline',
      ),
    ],
  );

  blocTest<TasksCubit, TasksState>(
    'delete removes optimistically on success',
    setUp: () => when(() => deleteTask('t1')).thenAnswer(
      (_) async => const Right<Failure, Unit>(unit),
    ),
    build: build,
    seed: () => TasksState(status: TasksStatus.success, tasks: <Task>[task]),
    act: (cubit) => cubit.deleteTask(task),
    expect: () => <TasksState>[
      const TasksState(status: TasksStatus.success),
    ],
  );

  blocTest<TasksCubit, TasksState>(
    'delete failure rolls back and sets transientError',
    setUp: () => when(() => deleteTask('t1')).thenAnswer(
      (_) async => const Left<Failure, Unit>(ServerFailure('Nope')),
    ),
    build: build,
    seed: () => TasksState(status: TasksStatus.success, tasks: <Task>[task]),
    act: (cubit) => cubit.deleteTask(task),
    expect: () => <TasksState>[
      const TasksState(status: TasksStatus.success),
      TasksState(
        status: TasksStatus.success,
        tasks: <Task>[task],
        transientError: 'Nope',
      ),
    ],
  );

  test('add appends the returned task and returns null', () async {
    when(() => addTask(any())).thenAnswer(
      (_) async => Right<Failure, Task>(newTask),
    );
    final cubit = build();

    final error = await cubit.addTask(
      title: 'New',
      priority: TaskPriority.high,
    );

    expect(error, isNull);
    expect(cubit.state.tasks, <Task>[newTask]);
    await cubit.close();
  });
}
