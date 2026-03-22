import 'dart:convert';
import 'package:http/http.dart' as http;
import 'posts_model.dart';

class PostsRepository {
    static const _base = 'https://jsonplaceholder.typicode.com';

    Future<List<Post>> fetchPosts() async {
        final uri = Uri.parse('$_base/posts');
        final response = await http.get(uri);

        if (response.statusCode != 200) {
            throw Exception('Failed to fetch posts');
        }

        final list = jsonDecode(response.body) as List<dynamic>;
        return list
        .map((e) => Post.fromJson(e as Map<String, dynamic>))
        .toList();
    }

    Future<Post> fetchPost(int id) async {
        final uri = Uri.parse('$_base/posts/$id');
        final response = await http.get(uri);

        if (response.statusCode != 200) {
            throw Exception('Failed to fetch post');
        }

        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return Post.fromJson(json);
    }

    Future<Post> createPost({required String title, required String body, required int userId}) async {
        final uri = Uri.parse('$_base/posts');
        final response = await http.post(uri, headers: {'Content-Type': 'application/json; charset=UTF-8'}, body: jsonEncode({
            'title': title,
            'body': body,
            'userId': userId,
        }));
        if (response.statusCode != 201 && response.statusCode != 200) {
            throw Exception('Failed to create post');
        }

        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return Post.fromJson(json);
    }

    Future<Post> updatePost({required int id, required String title, required String body, required int userId}) async {
        final uri = Uri.parse('$_base/posts/$id');
        final response = await http.put(uri, headers: {'Content-Type': 'application/json; charset=UTF-8'}, body: jsonEncode({
            'title': title,
            'body': body,
            'userId': userId,
        }));
        if (response.statusCode != 200) {
            throw Exception('Failed to update post');
        }

        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return Post.fromJson(json);
    }

    Future<void> deletePost(int id) async {
        final uri = Uri.parse('$_base/posts/$id');
        final response = await http.delete(uri);
        if (response.statusCode != 200) {
            throw Exception('Failed to delete post');
        }
    }
}