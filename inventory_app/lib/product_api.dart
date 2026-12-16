import 'dart:convert';

import 'package:http/http.dart' as http;

import 'product.dart';

class ProductApi {
  static const _base = String.fromEnvironment('API_BASE_URL');
  static const _timeout = Duration(seconds: 15);
  static const _headers = {'Accept': 'application/json'};
  static const _jsonHeaders = {..._headers, 'Content-Type': 'application/json'};

  Uri _url([int? id]) {
    if (_base.isEmpty) {
      throw const ApiException('Isi API_BASE_URL saat menjalankan Flutter.');
    }
    return Uri.parse(id == null ? '$_base/products' : '$_base/products/$id');
  }

  Future<List<Product>> list() async {
    final res = await http.get(_url(), headers: _headers).timeout(_timeout);
    _expect(res, 200);
    final rows = _decode(res)['data'] as List<dynamic>;
    return rows
        .map((row) => Product.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<Product> detail(int id) async {
    final res = await http.get(_url(id), headers: _headers).timeout(_timeout);

    _expect(res, 200);
    return Product.fromJson(_decode(res)['data'] as Map<String, dynamic>);
  }

  Future<void> save(Map<String, dynamic> fields, {int? id}) async {
    final body = jsonEncode(fields);
    final task = id == null
        ? http.post(_url(), headers: _jsonHeaders, body: body)
        : http.patch(_url(id), headers: _jsonHeaders, body: body);
    _expect(await task.timeout(_timeout), id == null ? 201 : 200);
  }

  Future<void> delete(int id) async {
    final res = await http
        .delete(_url(id), headers: _headers)
        .timeout(_timeout);
    _expect(res, 204);
  }

  Map<String, dynamic> _decode(http.Response res) =>
      jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;

  void _expect(http.Response res, int expected) {
    if (res.statusCode == expected) return;

    final status = res.statusCode;
    if (status == 422) {
      final errors = _decode(res)['errors'] as Map<String, dynamic>;
      final messages = errors.values.expand((value) => value as List);
      throw ApiException('Data tidak valid (422). ${messages.join(' ')}');
    }
    if (status == 404) {
      throw const ApiException('Produk atau endpoint tidak ditemukan (404).');
    }
    throw ApiException('Laravel mengembalikan HTTP $status.');
  }
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
