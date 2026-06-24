import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:sprinto/core/network/auth_event_bus.dart';
import 'package:sprinto/core/network/auth_interceptor.dart';
import 'package:sprinto/core/network/token_provider.dart';
import 'package:sprinto/core/network/token_refresh_interceptor.dart';

/// A stateful in-memory [TokenProvider]. Token rotation is observable here:
/// every successful refresh calls [saveTokens] exactly once, so [saveCount] is a
/// faithful counter of "how many times did we actually refresh".
class _FakeTokenProvider implements TokenProvider {
  _FakeTokenProvider({this.access, this.refresh});

  String? access;
  String? refresh;
  int saveCount = 0;
  int clearCount = 0;

  @override
  Future<String?> getAccessToken() async => access;

  @override
  Future<String?> getRefreshToken() async => refresh;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    access = accessToken;
    refresh = refreshToken;
    saveCount++;
  }

  @override
  Future<void> clearTokens() async {
    access = null;
    refresh = null;
    clearCount++;
  }
}

void main() {
  const baseUrl = 'https://api.test';
  const protected = '/protected';
  const refreshPath = '/auth/refresh';

  late _FakeTokenProvider tokenProvider;
  late AuthEventBus eventBus;
  late List<AuthEvent> events;
  late StreamSubscription<AuthEvent> eventSub;

  // The main client mirrors production: auth header on the way out, refresh on
  // the way back. `bareDio` is the interceptor-free client the refresh path uses.
  late Dio dio;
  late Dio bareDio;
  late DioAdapter dioAdapter;
  late DioAdapter bareAdapter;

  setUp(() {
    tokenProvider = _FakeTokenProvider(
      access: 'old-access',
      refresh: 'refresh-1',
    );
    eventBus = AuthEventBus();
    events = <AuthEvent>[];
    eventSub = eventBus.stream.listen(events.add);

    dio = Dio(BaseOptions(baseUrl: baseUrl));
    bareDio = Dio(BaseOptions(baseUrl: baseUrl));
    dioAdapter = DioAdapter(dio: dio);
    bareAdapter = DioAdapter(dio: bareDio);

    dio.interceptors
      ..add(AuthInterceptor(tokenProvider))
      ..add(
        TokenRefreshInterceptor(
          bareDio: bareDio,
          tokenProvider: tokenProvider,
          authEventBus: eventBus,
        ),
      );
  });

  tearDown(() async {
    await eventSub.cancel();
    await eventBus.dispose();
  });

  void stubRefreshSuccess() {
    bareAdapter.onPost(
      refreshPath,
      (server) => server.reply(200, <String, dynamic>{
        'access_token': 'new-access',
        'refresh_token': 'refresh-2',
      }),
      // Matching the body also asserts we send the stored refresh token.
      data: <String, dynamic>{'refresh_token': 'refresh-1'},
    );
  }

  test(
    'single 401 triggers one refresh and replays with the new bearer',
    () async {
      dioAdapter.onGet(
        protected,
        (server) => server.reply(401, <String, dynamic>{'detail': 'expired'}),
      );
      stubRefreshSuccess();
      bareAdapter.onGet(
        protected,
        (server) => server.reply(200, <String, dynamic>{'ok': true}),
      );

      // Record the bearer the replay actually carried.
      String? replayBearer;
      bareDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path == protected) {
              replayBearer = options.headers['Authorization'] as String?;
            }
            handler.next(options);
          },
        ),
      );

      final response = await dio.get<Map<String, dynamic>>(protected);

      expect(response.statusCode, 200);
      expect(response.data, <String, dynamic>{'ok': true});
      expect(replayBearer, 'Bearer new-access');
      expect(tokenProvider.saveCount, 1);
      expect(tokenProvider.access, 'new-access');
      expect(tokenProvider.refresh, 'refresh-2');
      expect(events, isEmpty);
    },
  );

  test('concurrent 401s trigger exactly one /auth/refresh', () async {
    dioAdapter.onGet(
      protected,
      (server) => server.reply(401, <String, dynamic>{'detail': 'expired'}),
    );
    stubRefreshSuccess();
    bareAdapter.onGet(
      protected,
      (server) => server.reply(200, <String, dynamic>{'ok': true}),
    );

    final responses = await Future.wait<Response<dynamic>>(
      <Future<Response<dynamic>>>[
        dio.get<dynamic>(protected),
        dio.get<dynamic>(protected),
        dio.get<dynamic>(protected),
      ],
    );

    expect(responses.every((r) => r.statusCode == 200), isTrue);
    // The dedup guard means the 2nd and 3rd requests reuse the rotated token.
    expect(tokenProvider.saveCount, 1);
    expect(tokenProvider.access, 'new-access');
    expect(events, isEmpty);
  });

  test(
    'failed refresh clears tokens, emits SessionExpired once, and rejects',
    () async {
      dioAdapter.onGet(
        protected,
        (server) => server.reply(401, <String, dynamic>{'detail': 'expired'}),
      );
      bareAdapter.onPost(
        refreshPath,
        (server) => server.reply(401, <String, dynamic>{'detail': 'invalid'}),
        data: <String, dynamic>{'refresh_token': 'refresh-1'},
      );

      await expectLater(
        dio.get<dynamic>(protected),
        throwsA(isA<DioException>()),
      );

      expect(tokenProvider.saveCount, 0);
      expect(tokenProvider.clearCount, 1);
      expect(tokenProvider.access, isNull);
      expect(events, <AuthEvent>[AuthEvent.sessionExpired]);
    },
  );

  test('a retried request that 401s again does not loop', () async {
    dioAdapter.onGet(
      protected,
      (server) => server.reply(401, <String, dynamic>{'detail': 'expired'}),
    );
    stubRefreshSuccess();
    // The replay also 401s — must surface the error, not refresh again.
    bareAdapter.onGet(
      protected,
      (server) => server.reply(401, <String, dynamic>{'detail': 'still'}),
    );

    await expectLater(
      dio.get<dynamic>(protected),
      throwsA(isA<DioException>()),
    );

    // Exactly one refresh; the second 401 did not start another cycle.
    expect(tokenProvider.saveCount, 1);
    expect(events, isEmpty);
  });

  test(
    'replay carries the full original request, not just the new bearer',
    () async {
      const path = '/things';
      // A POST with a body and a query string that must survive the round-trip.
      dioAdapter.onPost(
        path,
        (server) => server.reply(401, <String, dynamic>{'detail': 'expired'}),
        data: <String, dynamic>{'name': 'widget'},
        queryParameters: <String, dynamic>{'notify': 'true'},
      );
      stubRefreshSuccess();
      bareAdapter.onPost(
        path,
        (server) => server.reply(201, <String, dynamic>{'id': 't1'}),
        data: <String, dynamic>{'name': 'widget'},
        queryParameters: <String, dynamic>{'notify': 'true'},
      );

      // Capture exactly what the replay sent on the bare client.
      String? replayedMethod;
      Object? replayedBody;
      Map<String, dynamic>? replayedQuery;
      String? replayedBearer;
      bareDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path == path) {
              replayedMethod = options.method;
              replayedBody = options.data;
              replayedQuery = options.queryParameters;
              replayedBearer = options.headers['Authorization'] as String?;
            }
            handler.next(options);
          },
        ),
      );

      final response = await dio.post<Map<String, dynamic>>(
        path,
        data: <String, dynamic>{'name': 'widget'},
        queryParameters: <String, dynamic>{'notify': 'true'},
      );

      expect(response.statusCode, 201);
      expect(replayedMethod, 'POST');
      expect(replayedBody, <String, dynamic>{'name': 'widget'});
      expect(replayedQuery, <String, dynamic>{'notify': 'true'});
      expect(replayedBearer, 'Bearer new-access');
    },
  );

  test('non-401 errors pass straight through without refreshing', () async {
    dioAdapter.onGet(
      protected,
      (server) => server.reply(500, <String, dynamic>{'detail': 'boom'}),
    );

    await expectLater(
      dio.get<dynamic>(protected),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'statusCode',
          500,
        ),
      ),
    );

    expect(tokenProvider.saveCount, 0);
    expect(tokenProvider.clearCount, 0);
    expect(events, isEmpty);
  });
}
