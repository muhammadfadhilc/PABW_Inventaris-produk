import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:inventory_app/product_form.dart';

void main() {
  testWidgets('Nama produk wajib diisi', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ProductForm())),
    );
    await tester.tap(find.text('Simpan'));
    await tester.pump();
    expect(find.text('Nama wajib diisi'), findsOneWidget);
  });
}
