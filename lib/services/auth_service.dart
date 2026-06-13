import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/usuario_model.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

class AuthService {
  Future<UsuarioModel?> login(String username, String password) async {
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/auth/login.php");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": username,
          "password": password,
        }),
      ).timeout(const Duration(seconds: 10));

      print("Respuesta cruda del servidor: ${response.body}");

      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        return UsuarioModel.fromJson(data["usuario"]);
      } else {
        throw AuthException(data["message"] ?? "Error desconocido en login");
      }
      
    } on http.ClientException catch (e) {
      print("ClientException: $e");
      throw AuthException("No se pudo conectar con el servidor.");
    } on TimeoutException catch (e) {
      print("TimeoutException: $e");
      throw AuthException("El servidor tardó demasiado en responder.");
    } on FormatException catch (e) {
      // Si llega aquí, es porque response.body NO es un JSON válido
      print("ERROR DE FORMATO (Posible error PHP): $e");
      throw AuthException("El servidor respondió con un formato inválido. Revisa el log de consola.");
    } catch (e) {
      print("Error general: $e");
      throw AuthException("Ocurrió un error al iniciar sesión: $e");
    }
  }
}
