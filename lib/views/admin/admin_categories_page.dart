import 'package:flutter/material.dart';
import '../../viewmodels/admin_viewmodel.dart';
import 'admin_widgets.dart';

class AdminCategoriesPage extends StatefulWidget {
  const AdminCategoriesPage({super.key});

  @override
  State<AdminCategoriesPage> createState() => _AdminCategoriesPageState();
}

class _AdminCategoriesPageState extends State<AdminCategoriesPage> {
  bool _seedRequested = false;
  final _adminViewModel = AdminViewModel();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kelola Kategori')),
    body: StreamBuilder<List<Map<String, dynamic>>>(
      stream: _adminViewModel.categoriesStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return AdminError(error: snapshot.error.toString());
        }
        if (!snapshot.hasData) return const AdminLoading();
        final categories = snapshot.data!;
        if (categories.isEmpty) {
          if (!_seedRequested) {
            _seedRequested = true;
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              try {
                await _adminViewModel.ensureDefaultCategories();
              } catch (error) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(error.toString())));
                }
              }
            });
          }
          return const AdminLoading();
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ...categories.map((category) {
              final id = category['id'] as String;
              final name = category['name'] as String? ?? 'Kategori';
              return Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.category_outlined,
                    color: adminInk,
                  ),
                  title: Text(name),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) {
                      if (action == 'edit') {
                        editCategory(context, id, name);
                      } else if (action == 'delete') {
                        deleteCategory(context, id, name);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus')),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => editCategory(context, null, ''),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Kategori'),
            ),
          ],
        );
      },
    ),
  );
}
