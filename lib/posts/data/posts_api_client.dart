import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:infinite_list_rl_example/posts/data/models/post.dart';

class PostsApiClientException implements Exception {
  const PostsApiClientException();
}

class PostsApiClient {
  PostsApiClient({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  static const _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const _defaultLimit = 20;

  final http.Client _httpClient;

  Future<List<Post>> getPosts({required int page}) async {
    final uri = Uri.parse('$_baseUrl/posts').replace(
      queryParameters: {
        '_page': '$page',
        '_limit': '$_defaultLimit',
      },
    );

    final http.Response response;
    try {
      response = await _httpClient.get(uri);
    } on Exception {
      throw const PostsApiClientException();
    }

    if (response.statusCode != 200) throw const PostsApiClientException();

    final body = jsonDecode(response.body) as List<dynamic>;
    return body
        .map((json) => Post.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
