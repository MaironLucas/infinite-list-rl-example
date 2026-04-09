import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:infinite_list_rl_example/posts/data/models/post.dart';
import 'package:infinite_list_rl_example/posts/data/posts_repository.dart';

part 'posts_event.dart';
part 'posts_state.dart';

class PostsBloc extends Bloc<PostsEvent, PostsState> {
  PostsBloc({required PostsRepository postsRepository})
      : _postsRepository = postsRepository,
        super(const PostsState()) {
    on<PostsFetched>(_onPostsFetched);
  }

  final PostsRepository _postsRepository;

  Future<void> _onPostsFetched(
    PostsFetched event,
    Emitter<PostsState> emit,
  ) async {
    if (state.hasReachedMax) return;
    try {
      if (state.status == PostsStatus.initial) {
        final posts = await _postsRepository.getPosts(page: 1);
        return emit(
          state.copyWith(
            status: PostsStatus.success,
            posts: posts,
            hasReachedMax: posts.isEmpty,
          ),
        );
      }
      emit(state.copyWith(status: PostsStatus.loading));
      final nextPage = (state.posts.length ~/ 20) + 1;
      final posts = await _postsRepository.getPosts(page: nextPage);
      emit(
        state.copyWith(
          status: PostsStatus.success,
          posts: List.of(state.posts)..addAll(posts),
          hasReachedMax: posts.isEmpty,
        ),
      );
    } on Exception {
      emit(state.copyWith(status: PostsStatus.failure));
    }
  }
}
