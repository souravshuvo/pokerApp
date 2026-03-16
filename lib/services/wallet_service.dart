import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/game_models.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';

class WalletService {
  static Future<Map<String, dynamic>> getBalance() async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}${AppConstants.walletEndpoint}'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return {'success': true, 'chips': data['chips']};
    }
    return {'success': false, 'message': data['message']};
  }

  static Future<Map<String, dynamic>> buyChips(String packageId, String paymentMethod) async {
    final token = await AuthService.getToken();
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}${AppConstants.buyChipsEndpoint}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'packageId': packageId, 'paymentMethod': paymentMethod}),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return {'success': true, 'chips': data['chips'], 'message': data['message']};
    }
    return {'success': false, 'message': data['message']};
  }

  static Future<List<Transaction>> getTransactions() async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}${AppConstants.transactionsEndpoint}'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((t) => Transaction.fromJson(t)).toList();
    }
    return [];
  }

  static Future<List<Map<String, dynamic>>> getChipPackages() async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/api/wallet/packages'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    }
    return [];
  }
}
