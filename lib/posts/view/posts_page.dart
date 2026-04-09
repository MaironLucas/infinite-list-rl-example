import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_list_rl_example/l10n/l10n.dart';
import 'package:infinite_list_rl_example/posts/bloc/posts_bloc.dart';
import 'package:infinite_list_rl_example/posts/data/posts_api_client.dart';
import 'package:infinite_list_rl_example/posts/data/posts_repository.dart';
import 'package:infinite_list_rl_example/posts/view/post_list_item.dart';
import 'package:very_good_infinite_list/very_good_infinite_list.dart';

class PostsPage extends StatelessWidget {
  const PostsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PostsBloc(
        postsRepository: HttpPostsRepository(
          apiClient: PostsApiClient(),
        ),
      )..add(const PostsFetched()),
      child: const PostsView(),
    );
  }
}

class PostsView extends StatelessWidget {
  const PostsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.postsAppBarTitle)),
      body: BlocBuilder<PostsBloc, PostsState>(
        builder: (context, state) {
          switch (state.status) {
            case PostsStatus.initial:
              return const Center(child: CircularProgressIndicator());
            case PostsStatus.failure:
              return Center(child: Text(l10n.postsErrorMessage));
            case PostsStatus.loading:
            case PostsStatus.success:
              return InfiniteList(
                itemCount: state.posts.length,
                isLoading: state.status == PostsStatus.loading,
                hasReachedMax: state.hasReachedMax,
                onFetchData: () =>
                    context.read<PostsBloc>().add(const PostsFetched()),
                emptyBuilder: (_) =>
                    Center(child: Text(l10n.postsEmptyMessage)),
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, index) =>
                    PostListItem(post: state.posts[index]),
              );
          }
        },
      ),
    );
  }
}
