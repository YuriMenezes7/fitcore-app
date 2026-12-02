// Comunicação HTTP/JSON: Flutter nunca acessa o MySQL diretamente.
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message, [this.statusCode = 0]);
  final String message;
  final int statusCode;
  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  // Chrome no PC: localhost; emulador Android: 10.0.2.2; celular: IP do PC.
  // Altere usando --dart-define=API_BASE_URL=http://ENDERECO:5000/api
  static const String baseUrl = String.fromEnvironment('API_BASE_URL',
      defaultValue: 'http://localhost:5000/api');
  final http.Client _client;
  String? token;

  Future<Map<String, dynamic>> request(String method, String path,
      {Map<String, dynamic>? data}) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String, String>{'Accept': 'application/json'};
    if (data != null) headers['Content-Type'] = 'application/json';
    if (token != null && token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    try {
      late final http.Response response;
      switch (method) {
        case 'GET':
          response = await _client.get(uri, headers: headers).timeout(const Duration(seconds: 15));
          break;
        case 'POST':
          response = await _client.post(uri, headers: headers,
              body: jsonEncode(data ?? <String, dynamic>{})).timeout(const Duration(seconds: 15));
          break;
        case 'PUT':
          response = await _client.put(uri, headers: headers,
              body: jsonEncode(data ?? <String, dynamic>{})).timeout(const Duration(seconds: 15));
          break;
        case 'DELETE':
          response = await _client.delete(uri, headers: headers,
              body: data == null ? null : jsonEncode(data)).timeout(const Duration(seconds: 15));
          break;
        default:
          throw const ApiException('Método HTTP não reconhecido.');
      }
      Map<String, dynamic> payload;
      try {
        final decoded = jsonDecode(response.body);
        payload = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
      } on FormatException {
        throw ApiException('A API respondeu com JSON inválido. Verifique o Flask.', response.statusCode);
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException((payload['erro'] ?? payload['mensagem'] ??
            'Erro HTTP ${response.statusCode}').toString(), response.statusCode);
      }
      return payload;
    } on TimeoutException {
      throw const ApiException('A API demorou a responder. Confira se o Flask está ligado.');
    } on http.ClientException catch (error) {
      throw ApiException('Não foi possível conectar ao Flask. Confira o endereço e o CORS. ${error.message}');
    }
  }

  void close() => _client.close();
}
