import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../profile/presentation/auth_provider.dart';
import '../data/category_repository.dart';
import '../domain/category_colors.dart';
import '../domain/category_icons.dart';
import '../domain/category_kind.dart';

class CategoryFormScreen extends ConsumerStatefulWidget {
  final String? categoryId;
  final String? initialType;

  const CategoryFormScreen({super.key, this.categoryId, this.initialType});

  @override
  ConsumerState<CategoryFormScreen> createState() =>
      _CategoryFormScreenState();
}

class _CategoryFormScreenState extends ConsumerState<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  String _type = CategoryKind.expense;
  String _icon = CategoryIcons.defaultName;
  int _color = CategoryColors.defaultValue;
  bool _loading = false;
  bool _initialized = false;

  bool get _isEdit => widget.categoryId != null;

  @override
  void initState() {
    super.initState();
    final t = widget.initialType;
    if (t != null && CategoryKind.all.contains(t)) _type = t;
    if (_isEdit) _loadExisting();
  }

  Future<void> _loadExisting() async {
    final found = await ref
        .read(categoryRepositoryProvider)
        .findById(widget.categoryId!);
    if (found == null || !mounted) return;
    setState(() {
      _nameCtrl.text = found.name;
      _type = found.type;
      _icon = found.icon ?? CategoryIcons.defaultName;
      _color = found.color ?? CategoryColors.defaultValue;
      _initialized = true;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final repo = ref.read(categoryRepositoryProvider);

      if (_isEdit) {
        await repo.update(
          id: widget.categoryId!,
          name: _nameCtrl.text,
          icon: _icon,
          color: _color,
        );
      } else {
        final workspace = ref.read(sessionProvider).activeWorkspace;
        if (workspace == null) {
          throw CategoryException('Tidak ada workspace aktif');
        }
        await repo.create(
          workspaceId: workspace.id,
          name: _nameCtrl.text,
          type: _type,
          icon: _icon,
          color: _color,
        );
      }
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentColor = Color(_color);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Kategori' : 'Kategori Baru'),
      ),
      body: !_initialized && _isEdit
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Preview
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: currentColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          CategoryIcons.fromName(_icon),
                          size: 40,
                          color: currentColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _nameCtrl,
                      autofocus: !_isEdit,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 32,
                      decoration: const InputDecoration(
                        labelText: 'Nama Kategori',
                        prefixIcon: Icon(Icons.label_outline),
                      ),
                      validator: (v) =>
                          (v?.trim() ?? '').isEmpty ? 'Nama wajib diisi' : null,
                    ),
                    if (!_isEdit) ...[
                      const SizedBox(height: 12),
                      Text('Tipe', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: CategoryKind.expense,
                            label: Text('Pengeluaran'),
                            icon: Icon(Icons.arrow_downward),
                          ),
                          ButtonSegment(
                            value: CategoryKind.income,
                            label: Text('Pemasukan'),
                            icon: Icon(Icons.arrow_upward),
                          ),
                        ],
                        selected: {_type},
                        onSelectionChanged: (s) =>
                            setState(() => _type = s.first),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text('Warna', style: theme.textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: CategoryColors.palette.map((c) {
                        final value = CategoryColors.toValue(c);
                        final selected = value == _color;
                        return InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => setState(() => _color = value),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: selected
                                  ? Border.all(
                                      color: theme.colorScheme.onSurface,
                                      width: 2.5,
                                    )
                                  : null,
                            ),
                            child: selected
                                ? const Icon(
                                    Icons.check,
                                    size: 20,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    Text('Ikon', style: theme.textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: CategoryIcons.names.map((name) {
                        final selected = name == _icon;
                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => setState(() => _icon = name),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: selected
                                  ? currentColor.withValues(alpha: 0.2)
                                  : theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(10),
                              border: selected
                                  ? Border.all(color: currentColor, width: 2)
                                  : null,
                            ),
                            child: Icon(
                              CategoryIcons.fromName(name),
                              color: selected
                                  ? currentColor
                                  : theme.colorScheme.onSurfaceVariant,
                              size: 22,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(_isEdit ? 'Simpan' : 'Buat Kategori'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
