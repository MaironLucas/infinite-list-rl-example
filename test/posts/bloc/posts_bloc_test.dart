import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infinite_list_rl_example/posts/posts.dart';
import 'package:mocktail/mocktail.dart';

class MockPostsRepository extends Mock implements PostsRepository {}

void main() {
  late MockPostsRepository postsRepository;

  final mockPosts = List.generate(
    20,
    (i) => Post(id: i + 1, userId: 1, title: 'title $i', body: 'body $i'),
  );

  setUp(() {
    postsRepository = MockPostsRepository();
  });

  group('PostsBloc', () {
    test('initial state is PostsState()', () {
      expect(
        PostsBloc(postsRepository: postsRepository).state,
        equals(const PostsState()),
      );
    });

    group('PostsFetched', () {
      blocTest<PostsBloc, PostsState>(
        'emits success with posts on first fetch',
        setUp: () {
          when(() => postsRepository.getPosts(page: 1))
              .thenAnswer((_) async => mockPosts);
        },
        build: () => PostsBloc(postsRepository: postsRepository),
        act: (bloc) => bloc.add(const PostsFetched()),
        expect: () => [
          PostsState(
            status: PostsStatus.success,
            posts: mockPosts,
          ),
        ],
      );

      blocTest<PostsBloc, PostsState>(
        'emits hasReachedMax: true when first page is empty',
        setUp: () {
          when(() => postsRepository.getPosts(page: 1))
              .thenAnswer((_) async => []);
        },
        build: () => PostsBloc(postsRepository: postsRepository),
        act: (bloc) => bloc.add(const PostsFetched()),
        expect: () => [
          const PostsState(
            status: PostsStatus.success,
            hasReachedMax: true,
          ),
        ],
      );

      blocTest<PostsBloc, PostsState>(
        'emits loading then success on subsequent fetch',
        seed: () => PostsState(status: PostsStatus.success, posts: mockPosts),
        setUp: () {
          when(() => postsRepository.getPosts(page: 2))
              .thenAnswer((_) async => mockPosts);
        },
        build: () => PostsBloc(postsRepository: postsRepository),
        act: (bloc) => bloc.add(const PostsFetched()),
        expect: () => [
          PostsState(status: PostsStatus.loading, posts: mockPosts),
          PostsState(
            status: PostsStatus.success,
            posts: [...mockPosts, ...mockPosts],
          ),
        ],
      );

      blocTest<PostsBloc, PostsState>(
        'emits hasReachedMax: true when subsequent page returns empty list',
        seed: () => PostsState(status: PostsStatus.success, posts: mockPosts),
        setUp: () {
          when(() => postsRepository.getPosts(page: 2))
              .thenAnswer((_) async => []);
        },
        build: () => PostsBloc(postsRepository: postsRepository),
        act: (bloc) => bloc.add(const PostsFetched()),
        expect: () => [
          PostsState(status: PostsStatus.loading, posts: mockPosts),
          PostsState(
            status: PostsStatus.success,
            posts: mockPosts,
            hasReachedMax: true,
          ),
        ],
      );

      blocTest<PostsBloc, PostsState>(
        'does nothing when hasReachedMax is true',
        seed: () => PostsState(
          status: PostsStatus.success,
          posts: mockPosts,
          hasReachedMax: true,
        ),
        build: () => PostsBloc(postsRepository: postsRepository),
        act: (bloc) => bloc.add(const PostsFetched()),
        expect: () => <PostsState>[],
        verify: (_) => verifyNever(
          () => postsRepository.getPosts(page: any(named: 'page')),
        ),
      );

      blocTest<PostsBloc, PostsState>(
        'emits failure on repository error during initial fetch',
        setUp: () {
          when(() => postsRepository.getPosts(page: 1))
              .thenThrow(Exception('error'));
        },
        build: () => PostsBloc(postsRepository: postsRepository),
        act: (bloc) => bloc.add(const PostsFetched()),
        expect: () => [
          const PostsState(status: PostsStatus.failure),
        ],
      );

      blocTest<PostsBloc, PostsState>(
        'emits loading then failure on repository error during subsequent '
            'fetch',
        seed: () => PostsState(status: PostsStatus.success, posts: mockPosts),
        setUp: () {
          when(() => postsRepository.getPosts(page: 2))
              .thenThrow(Exception('error'));
        },
        build: () => PostsBloc(postsRepository: postsRepository),
        act: (bloc) => bloc.add(const PostsFetched()),
        expect: () => [
          PostsState(status: PostsStatus.loading, posts: mockPosts),
          PostsState(status: PostsStatus.failure, posts: mockPosts),
        ],
      );
    });
  });
}
