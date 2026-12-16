import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/presentation/empty_state.dart';
import '../domain/category_colors.dart';
import '../domain/category_icons.dart';
import '../domain/category_kind.dart';
import 'category_provider.dart';

class CategoryListScreen extends ConsumerStatefulWidget {
  const CategoryListScreen({super.key});

  @override
  ConsumerState<CategoryListScreen> createState() =>
      _CategoryListScreenState();
}

class _CategoryListScreenState extends ConsumerState<CategoryListScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kategori'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Pengeluaran'),
            Tab(text: 'Pemasukan'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Kelola Tag',
            icon: const Icon(Icons.label_outline),
            onPressed: () => context.push(Routes.tags),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final type =
              _tab.index == 0 ? CategoryKind.expense : CategoryKind.income;
          context.push('${Routes.categoryNew}?type=$type');
        },
        icon: const Icon(Icons.add),
        label: const Text('Kategori Baru'),
      ),
      body: TabBarView(
        controller: _tab,
        children: const [
          _CategoryTab(type: CategoryKind.expense),
          _CategoryTab(type: CategoryKind.income),
        ],
      ),
    );
  }
}

class _CategoryTab extends ConsumerWidget {
  final String type;
  const _CategoryTab({required this.type});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(categoriesProvider(type));

    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (list) {
        if (list.isEmpty) {
          return const EmptyState(
            icon: Icons.category_outlined,
            title: 'Belum ada kategori',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, i) => _CategoryTile(category: list[i]),
        );
      },
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final Category category;
  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context) {
    final color = CategoryColors.fromValue(category.color);
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        onTap: category.isSystem
            ? null
            : () => context.push('${Routes.categories}/${category.id}/edit'),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            CategoryIcons.fromName(category.icon),
            color: color,
            size: 20,
          ),
        ),
        title: Text(category.name),
        trailing: category.isSystem
            ? Chip(
                label: const Text('Sistem', style: TextStyle(fontSize: 11)),
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                padding: EdgeInsets.zero,
              )
            : const Icon(Icons.chevron_right),
      ),
    );
  }
}
