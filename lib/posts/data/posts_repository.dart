import 'package:infinite_list_rl_example/posts/data/models/post.dart';
import 'package:infinite_list_rl_example/posts/data/posts_api_client.dart';

// Provides a testable interface for the posts data layer,
// enabling dependency injection and mocking in tests.
// ignore: one_member_abstracts
abstract class PostsRepository {
  Future<List<Post>> getPosts({required int page});
}

class HttpPostsRepository implements PostsRepository {
  const HttpPostsRepository({required PostsApiClient apiClient})
      : _apiClient = apiClient;

  final PostsApiClient _apiClient;

  @override
  Future<List<Post>> getPosts({required int page}) =>
      _apiClient.getPosts(page: page);
}
