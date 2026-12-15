import 'package:flutter/material.dart';

import '../services/wishlist_service.dart';

class WishlistScreen extends StatefulWidget {
  final String coupleId;

  const WishlistScreen({super.key, required this.coupleId});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  final _service = WishlistService();
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  List<Map<String, dynamic>> _wishlist = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _loadWishlist() async {
    try {
      final data = await _service.getWishlist(widget.coupleId);
      if (!mounted) return;
      setState(() {
        _wishlist = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showError('Erro ao carregar a lista');
    }
  }

  Future<void> _addWishlist() async {
    if (_titleController.text.trim().isEmpty) return;
    try {
      await _service.addWishlist(
        widget.coupleId,
        _titleController.text.trim(),
        _categoryController.text.trim().isEmpty
            ? 'Geral'
            : _categoryController.text.trim(),
      );
      _titleController.clear();
      _categoryController.clear();
      await _loadWishlist();
    } catch (e) {
      _showError('Erro ao adicionar item');
    }
  }

  Future<void> _toggle(Map<String, dynamic> item) async {
    try {
      await _service.toggleWishlist(
        item['id'].toString(),
        !(item['is_completed'] as bool? ?? false),
      );
      await _loadWishlist();
    } catch (e) {
      _showError('Erro ao atualizar item');
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    try {
      await _service.deleteWishlist(item['id'].toString());
      await _loadWishlist();
    } catch (e) {
      _showError('Erro ao apagar item');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lista de Desejos')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: _wishlist.length,
                    itemBuilder: (context, index) {
                      final item = _wishlist[index];
                      final done = item['is_completed'] as bool? ?? false;
                      return ListTile(
                        leading: Checkbox(
                          value: done,
                          onChanged: (_) => _toggle(item),
                        ),
                        title: Text(
                          item['title']?.toString() ?? '',
                          style: TextStyle(
                            decoration:
                                done ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        subtitle: Text(item['category']?.toString() ?? ''),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _delete(item),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            hintText: 'Novo desejo',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _categoryController,
                          decoration: const InputDecoration(
                            hintText: 'Categoria',
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: _addWishlist,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}