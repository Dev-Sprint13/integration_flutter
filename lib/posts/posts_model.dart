class Post {
    final int userId;
    final int id;
    final String title;
    final String body;

    const Post({
        required this.userId,
        required this.id,
        required this.title,
        required this.body,
    });

    factory Post.fromJson(Map<String, dynamic> json) {
        return Post(
            userId: json['userId'],
            id: json['id'],
            title: json['title'],
            body: json['body'],
        );
    }

    Map<String, dynamic> toJson() {
      return {
        'userId': userId,
        'id': id,
        'title': title,
        'body': body,
      };
    }

    Map<String, dynamic> toCreateJson() {
        return {
            'userId': userId,
            'title': title,
            'body': body,
        };
    }
}