import 'package:material_ui/material_ui.dart';

import 'product_page.dart';

void main() => runApp(const InventoryApp());

class InventoryApp extends StatelessWidget {
  const InventoryApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Inventaris Produk',
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    home: const ProductPage(),
  );
}
