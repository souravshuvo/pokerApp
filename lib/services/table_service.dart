import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/game_models.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';

class TableService {
  static Future<List<GameTable>> getTables() async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}${AppConstants.tablesEndpoint}'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((t) => GameTable.fromJson(t)).toList();
    }
    return [];
  }

  static Future<GameTable?> getTable(String tableId) async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}${AppConstants.tablesEndpoint}/$tableId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return GameTable.fromJson(jsonDecode(response.body));
    }
    return null;
  }
}
