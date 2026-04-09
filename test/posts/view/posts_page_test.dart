import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infinite_list_rl_example/posts/posts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:very_good_infinite_list/very_good_infinite_list.dart';

import '../../helpers/helpers.dart';

class MockPostsBloc extends MockBloc<PostsEvent, PostsState>
    implements PostsBloc {}

void main() {
  // Declare as PostsBloc so BlocProvider.value infers T = PostsBloc,
  // allowing BlocBuilder<PostsBloc, PostsState> to find the provider.
  late PostsBloc postsBloc;

  final mockPosts = List.generate(
    5,
    (i) => Post(id: i + 1, userId: 1, title: 'title $i', body: 'body $i'),
  );

  setUp(() {
    postsBloc = MockPostsBloc();
    whenListen(
      postsBloc,
      const Stream<PostsState>.empty(),
      initialState: const PostsState(),
    );
  });

  setUpAll(() {
    registerFallbackValue(const PostsFetched());
  });

  Widget buildSubject() {
    return BlocProvider.value(
      value: postsBloc,
      child: const PostsView(),
    );
  }

  group('PostsView', () {
    testWidgets('renders CircularProgressIndicator on initial status',
        (tester) async {
      whenListen(
        postsBloc,
        const Stream<PostsState>.empty(),
        initialState: const PostsState(),
      );
      await tester.pumpApp(buildSubject());
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('renders error message on failure status with no posts',
        (tester) async {
      const failureState = PostsState(status: PostsStatus.failure);
      whenListen(
        postsBloc,
        const Stream<PostsState>.empty(),
        initialState: failureState,
      );
      await tester.pumpApp(buildSubject());
      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('renders InfiniteList on success status', (tester) async {
      final successState = PostsState(
        status: PostsStatus.success,
        posts: mockPosts,
      );
      whenListen(
        postsBloc,
        const Stream<PostsState>.empty(),
        initialState: successState,
      );
      await tester.pumpApp(buildSubject());
      expect(find.byType(InfiniteList), findsOneWidget);
    });

    testWidgets('renders InfiniteList with isLoading on loading status',
        (tester) async {
      final loadingState = PostsState(
        status: PostsStatus.loading,
        posts: mockPosts,
      );
      whenListen(
        postsBloc,
        const Stream<PostsState>.empty(),
        initialState: loadingState,
      );
      await tester.pumpApp(buildSubject());
      expect(find.byType(InfiniteList), findsOneWidget);
      final infiniteList =
          tester.widget<InfiniteList>(find.byType(InfiniteList));
      expect(infiniteList.isLoading, isTrue);
    });

    testWidgets('renders a PostListItem for each post', (tester) async {
      final successState = PostsState(
        status: PostsStatus.success,
        posts: mockPosts,
      );
      whenListen(
        postsBloc,
        const Stream<PostsState>.empty(),
        initialState: successState,
      );
      await tester.pumpApp(buildSubject());
      expect(find.byType(PostListItem), findsNWidgets(mockPosts.length));
    });

    testWidgets('adds PostsFetched when onFetchData is triggered',
        (tester) async {
      final successState = PostsState(
        status: PostsStatus.success,
        posts: mockPosts,
      );
      whenListen(
        postsBloc,
        const Stream<PostsState>.empty(),
        initialState: successState,
      );
      await tester.pumpApp(buildSubject());

      final infiniteList =
          tester.widget<InfiniteList>(find.byType(InfiniteList));
      infiniteList.onFetchData();

      verify(() => postsBloc.add(const PostsFetched())).called(1);
    });

    testWidgets('renders empty message when success with no posts',
        (tester) async {
      const emptyState = PostsState(status: PostsStatus.success);
      whenListen(
        postsBloc,
        const Stream<PostsState>.empty(),
        initialState: emptyState,
      );
      await tester.pumpApp(buildSubject());
      expect(find.text('No posts found.'), findsOneWidget);
    });
  });
}
