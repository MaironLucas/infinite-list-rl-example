import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:infinite_list_rl_example/posts/posts.dart';
import 'package:mocktail/mocktail.dart';

class MockHttpClient extends Mock implements http.Client {}

class MockResponse extends Mock implements http.Response {}

void main() {
  late MockHttpClient httpClient;
  late PostsApiClient apiClient;

  final mockPostJson = {
    'id': 1,
    'userId': 1,
    'title': 'test title',
    'body': 'test body',
  };

  setUp(() {
    httpClient = MockHttpClient();
    apiClient = PostsApiClient(httpClient: httpClient);
  });

  setUpAll(() {
    registerFallbackValue(Uri());
  });

  group('PostsApiClient', () {
    group('getPosts', () {
      test('makes GET request with correct page and limit params', () async {
        final response = MockResponse();
        when(() => response.statusCode).thenReturn(200);
        when(() => response.body).thenReturn(jsonEncode([mockPostJson]));
        when(() => httpClient.get(any())).thenAnswer((_) async => response);

        await apiClient.getPosts(page: 2);

        final captured = verify(() => httpClient.get(captureAny())).captured;
        final uri = captured.first as Uri;
        expect(uri.queryParameters['_page'], equals('2'));
        expect(uri.queryParameters['_limit'], equals('20'));
        expect(uri.host, equals('jsonplaceholder.typicode.com'));
        expect(uri.path, equals('/posts'));
      });

      test('returns list of posts on 200 response', () async {
        final response = MockResponse();
        when(() => response.statusCode).thenReturn(200);
        when(() => response.body).thenReturn(jsonEncode([mockPostJson]));
        when(() => httpClient.get(any())).thenAnswer((_) async => response);

        final posts = await apiClient.getPosts(page: 1);

        expect(posts, hasLength(1));
        expect(
          posts.first,
          equals(
            Post.fromJson(mockPostJson),
          ),
        );
      });

      test('throws PostsApiClientException on non-200 response', () async {
        final response = MockResponse();
        when(() => response.statusCode).thenReturn(404);
        when(() => httpClient.get(any())).thenAnswer((_) async => response);

        expect(
          () => apiClient.getPosts(page: 1),
          throwsA(isA<PostsApiClientException>()),
        );
      });

      test('throws PostsApiClientException on network error', () async {
        when(() => httpClient.get(any())).thenThrow(Exception('network error'));

        expect(
          () => apiClient.getPosts(page: 1),
          throwsA(isA<PostsApiClientException>()),
        );
      });
    });
  });
}
