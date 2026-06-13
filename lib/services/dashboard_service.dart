import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
class DashboardService {
  Future<Map<String, dynamic>> obtenerDatos() async {
    final url = Uri.parse(
      "${ApiConfig.baseUrl}/dashboard/dashboard_admin.php",
    );
    final response = await http.get(url);
    return jsonDecode(response.body);
  }
}