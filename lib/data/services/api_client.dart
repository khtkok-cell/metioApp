import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/config/env.dart';
import '../../core/errors/app_exceptions.dart';

/// Petit client HTTP commun : GET + décodage JSON + traduction des erreurs
/// techniques (SocketException, TimeoutException…) en AppException.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Map<String, dynamic>> getJson(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(Env.timeout);

      if (response.statusCode == 400 || response.statusCode == 404) {
        throw const CityNotFoundException();
      }
      if (response.statusCode != 200) {
        throw ServerException(response.statusCode);
      }

      // utf8.decode évite les accents mal affichés (ex. "Fès").
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const UnknownException('Réponse du serveur inattendue.');
      }
      return decoded;
    } on SocketException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const TimeoutAppException();
    } on FormatException {
      throw const UnknownException('Réponse du serveur illisible.');
    }
  }
}
