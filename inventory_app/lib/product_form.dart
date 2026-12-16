import 'package:material_ui/material_ui.dart';

import 'product.dart';

class ProductForm extends StatefulWidget {
  const ProductForm({super.key, this.product});
  final Product? product;

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _price = TextEditingController(
    text: widget.product?.price.toString() ?? '0',
  );
  late final _stock = TextEditingController(
    text: widget.product?.stock.toString() ?? '0',
  );

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  String? _number(String? text) {
    final value = int.tryParse(text?.trim() ?? '', radix: 10);
    if (value == null || value < 0 || value > 2147483647) {
      return 'Masukkan bilangan bulat 0–2147483647';
    }
    return null;
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, <String, dynamic>{
      'name': _name.text.trim(),
      'price': int.parse(_price.text.trim(), radix: 10),
      'stock': int.parse(_stock.text.trim(), radix: 10),
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.product == null ? 'Tambah produk' : 'Edit produk'),
    content: SingleChildScrollView(
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Nama'),
              validator: (text) =>
                  (text ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
            ),
            TextFormField(
              controller: _price,
              validator: _number,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga dalam rupiah',
              ),
            ),
            TextFormField(
              controller: _stock,
              validator: _number,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stok'),
            ),
          ],
        ),
      ),
    ),

    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Simpan')),
    ],
  );
}
