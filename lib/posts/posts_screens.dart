import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'posts_model.dart';
import 'posts_providers.dart';

class PostsListScreen extends ConsumerWidget {
  const PostsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPosts = ref.watch(postsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(postsListProvider),
          ),
        ],
      ),
      body: asyncPosts.when(
        data: (posts) => ListView.builder(
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            return ListTile(
              title: Text(post.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('ID ${post.id} · user ${post.userId}'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PostDetailScreen(postId: post.id),
                  ),
                );
              },
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur : $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => const PostEditorScreen(),
            ),
          );
          if (created == true && context.mounted) {
            ref.invalidate(postsListProvider);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class PostDetailScreen extends ConsumerWidget {
  const PostDetailScreen({super.key, required this.postId});

  final int postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPost = ref.watch(postProvider(postId));

    return Scaffold(
      appBar: AppBar(
        title: Text('Post #$postId'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: asyncPost.maybeWhen(
              data: (post) => () async {
                final ok = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => PostEditorScreen(existing: post),
                  ),
                );
                if (ok == true && context.mounted) {
                  ref.invalidate(postProvider(postId));
                  ref.invalidate(postsListProvider);
                }
              },
              orElse: () => null,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: asyncPost.maybeWhen(
              data: (post) => () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Supprimer ?'),
                    content: Text(post.title),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Annuler'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Supprimer'),
                      ),
                    ],
                  ),
                );
                if (confirm != true || !context.mounted) return;
                try {
                  await ref.read(postsRepositoryProvider).deletePost(post.id);
                  if (context.mounted) {
                    ref.invalidate(postsListProvider);
                    Navigator.of(context).pop();
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erreur : $e')),
                    );
                  }
                }
              },
              orElse: () => null,
            ),
          ),
        ],
      ),
      body: asyncPost.when(
        data: (post) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(post.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Expanded(child: SingleChildScrollView(child: Text(post.body))),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur : $e')),
      ),
    );
  }
}

class PostEditorScreen extends ConsumerStatefulWidget {
  const PostEditorScreen({super.key, this.existing});

  final Post? existing;

  @override
  ConsumerState<PostEditorScreen> createState() => _PostEditorScreenState();
}

class _PostEditorScreenState extends ConsumerState<PostEditorScreen> {
  late final TextEditingController _userIdCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _userIdCtrl = TextEditingController(text: p != null ? '${p.userId}' : '1');
    _titleCtrl = TextEditingController(text: p?.title ?? '');
    _bodyCtrl = TextEditingController(text: p?.body ?? '');
  }

  @override
  void dispose() {
    _userIdCtrl.dispose();
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final userId = int.tryParse(_userIdCtrl.text.trim());
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('userId invalide')),
      );
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(postsRepositoryProvider);
    try {
      if (widget.existing == null) {
        await repo.createPost(
          userId: userId,
          title: _titleCtrl.text.trim(),
          body: _bodyCtrl.text.trim(),
        );
      } else {
        await repo.updatePost(
          id: widget.existing!.id,
          userId: userId,
          title: _titleCtrl.text.trim(),
          body: _bodyCtrl.text.trim(),
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Modifier' : 'Nouveau post')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _userIdCtrl,
            decoration: const InputDecoration(labelText: 'userId'),
            keyboardType: TextInputType.number,
          ),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Titre'),
          ),
          TextField(
            controller: _bodyCtrl,
            decoration: const InputDecoration(labelText: 'Corps'),
            maxLines: 6,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(isEdit ? 'Enregistrer' : 'Créer'),
          ),
        ],
      ),
    );
  }
}