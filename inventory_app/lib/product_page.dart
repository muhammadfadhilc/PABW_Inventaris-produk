import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'product.dart';
import 'product_api.dart';
import 'product_form.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final _api = ProductApi();
  late Future<List<Product>> _products = _api.list();
  bool _busy = false;

  void _reload() => setState(() => _products = _api.list());

  String _message(Object error) => switch (error) {
    ApiException() => error.message,
    TimeoutException() => 'Waktu koneksi habis. Periksa server dan daftar.',
    _ => 'Gagal membaca API. Periksa koneksi dan format respons Laravel.',
  };

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_message(error))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit({Product? product}) => _run(() async {
    final fields = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => ProductForm(product: product),
    );
    if (fields == null || !mounted) return;
    await _api.save(fields, id: product?.id);
    if (mounted) _reload();
  });
  Future<void> _detail(int id) => _run(() async {
    final product = await _api.detail(id);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(product.name),
        content: Text(
          'ID: ${product.id}\nHarga: Rp${product.price}\nStok: ${product.stock}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  });

  Future<void> _delete(Product product) => _run(() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Hapus ${product.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _api.delete(product.id);
    if (mounted) _reload();
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Inventaris Produk'),
      actions: [
        IconButton(
          tooltip: 'Muat ulang',
          icon: const Icon(Icons.refresh),
          onPressed: _busy ? null : _reload,
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Tambah produk',
      onPressed: _busy ? null : () => _edit(),
      child: const Icon(Icons.add),
    ),
    body: FutureBuilder<List<Product>>(
      future: _products,
      builder: (_, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text(_message(snap.error!)));
        final products = snap.data!;
        if (products.isEmpty) {
          return const Center(child: Text('Belum ada produk'));
        }
        return ListView.builder(
          itemCount: products.length,
          itemBuilder: (_, i) {
            final p = products[i];
            return ListTile(
              title: Text(p.name),
              subtitle: Text('Rp${p.price} · Stok ${p.stock}'),
              onTap: _busy ? null : () => _detail(p.id),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit),
                    onPressed: _busy ? null : () => _edit(product: p),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: _busy ? null : () => _delete(p),
                  ),
                ],
              ),
            );
          },
        );
      },
    ),
  );
}
