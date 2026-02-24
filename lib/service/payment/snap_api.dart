import 'dart:convert';
import 'package:http/http.dart' as http;

class SnapResponse {
  final String token;
  final String redirectUrl;

  SnapResponse({required this.token, required this.redirectUrl});

  factory SnapResponse.fromJson(Map<String, dynamic> json) {
    return SnapResponse(
      token: json['token'] as String,
      redirectUrl: json['redirect_url'] as String,
    );
  }
}

class SnapApi {
  static const String _baseUrl =
      'https://counties-inspired-healthcare-cheap.trycloudflare.com';

  Future<SnapResponse> createSnap({
    required String orderId,
    required int amount,
  }) async {
    final url = Uri.parse('$_baseUrl/create-snap');

    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'order_id': orderId, 'amount': amount}),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return SnapResponse.fromJson(data);
    } else {
      throw Exception('Gagal create SNAP: ${res.statusCode} - ${res.body}');
    }
  }
}
