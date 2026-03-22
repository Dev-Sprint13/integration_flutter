import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'posts_model.dart';
import 'posts_repository.dart';

final postsRepositoryProvider = Provider<PostsRepository>((ref) {
    return PostsRepository();
});

final postsListProvider = FutureProvider<List<Post>>((ref) async {
    return ref.watch(postsRepositoryProvider).fetchPosts();
});

final postProvider = FutureProvider.family<Post, int>((ref, id) async {
    return ref.watch(postsRepositoryProvider).fetchPost(id);
});