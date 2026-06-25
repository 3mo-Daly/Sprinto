import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sprinto/core/error/failures.dart';
import 'package:sprinto/core/network/auth_event_bus.dart';
import 'package:sprinto/core/usecase/usecase.dart';
import 'package:sprinto/features/auth/domain/entities/user.dart';
import 'package:sprinto/features/auth/domain/usecases/check_auth_status.dart';
import 'package:sprinto/features/auth/domain/usecases/get_current_user.dart';
import 'package:sprinto/features/auth/domain/usecases/login.dart';
import 'package:sprinto/features/auth/domain/usecases/logout.dart';
import 'package:sprinto/features/auth/domain/usecases/register.dart';
import 'package:sprinto/features/auth/presentation/cubit/auth_cubit.dart';

class _MockLogin extends Mock implements Login {}

class _MockRegister extends Mock implements Register {}

class _MockLogout extends Mock implements Logout {}

class _MockGetCurrentUser extends Mock implements GetCurrentUser {}

class _MockCheckAuthStatus extends Mock implements CheckAuthStatus {}

void main() {
  const user = User(id: 'u1', name: 'Maya Okafor', email: 'maya@sprinto.app');

  late _MockLogin login;
  late _MockRegister register;
  late _MockLogout logout;
  late _MockGetCurrentUser getCurrentUser;
  late _MockCheckAuthStatus checkAuthStatus;
  late AuthEventBus eventBus;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const LoginParams(email: '', password: ''));
  });

  setUp(() {
    login = _MockLogin();
    register = _MockRegister();
    logout = _MockLogout();
    getCurrentUser = _MockGetCurrentUser();
    checkAuthStatus = _MockCheckAuthStatus();
    eventBus = AuthEventBus();
  });

  tearDown(() => eventBus.dispose());

  AuthCubit build() => AuthCubit(
    login: login,
    register: register,
    logout: logout,
    getCurrentUser: getCurrentUser,
    checkAuthStatus: checkAuthStatus,
    authEventBus: eventBus,
  );

  blocTest<AuthCubit, AuthState>(
    'login success authenticates with the user',
    setUp: () => when(() => login(any())).thenAnswer(
      (_) async => const Right<Failure, User>(user),
    ),
    build: build,
    seed: () => const AuthState(status: AuthStatus.unauthenticated),
    act: (cubit) => cubit.login(email: 'maya@sprinto.app', password: 'pw'),
    expect: () => const <AuthState>[
      AuthState(status: AuthStatus.unauthenticated, isSubmitting: true),
      AuthState(status: AuthStatus.authenticated, user: user),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'login failure surfaces the error message',
    setUp: () => when(() => login(any())).thenAnswer(
      (_) async => const Left<Failure, User>(AuthFailure('Bad credentials')),
    ),
    build: build,
    seed: () => const AuthState(status: AuthStatus.unauthenticated),
    act: (cubit) => cubit.login(email: 'maya@sprinto.app', password: 'pw'),
    expect: () => const <AuthState>[
      AuthState(status: AuthStatus.unauthenticated, isSubmitting: true),
      AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Bad credentials',
      ),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'auto-login authenticates from a cached user',
    setUp: () {
      when(() => checkAuthStatus(any())).thenAnswer(
        (_) async => const Right<Failure, User?>(user),
      );
      when(() => getCurrentUser(any())).thenAnswer(
        (_) async => const Right<Failure, User>(user),
      );
    },
    build: build,
    act: (cubit) => cubit.checkAuthStatus(),
    expect: () => const <AuthState>[
      AuthState(status: AuthStatus.authenticated, user: user),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'auto-login resolves to unauthenticated with no cached session',
    setUp: () => when(() => checkAuthStatus(any())).thenAnswer(
      (_) async => const Right<Failure, User?>(null),
    ),
    build: build,
    act: (cubit) => cubit.checkAuthStatus(),
    expect: () => const <AuthState>[
      AuthState(status: AuthStatus.unauthenticated),
    ],
  );
}
