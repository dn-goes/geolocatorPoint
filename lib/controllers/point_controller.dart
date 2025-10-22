import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

class PointController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Local de trabalho fixo (Limeira)
  final double _latServico = -22.5645;
  final double _lonServico = -47.4006;

  // Raio permitido para registro (em metros)
  final double raioPermitido;

  PointController({this.raioPermitido = 100});

  /// Tenta registrar o ponto para o usuário [userId].
  /// Retorna um Map com 'success':bool e 'message':String (sucesso ou erro)
  Future<Map<String, dynamic>> registrarPonto(String userId) async {
    try {
      // Verifica se o GPS está ativado
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return {'success': false, 'message': 'Ative o GPS para registrar o ponto.'};
      }

      // Verifica permissões
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return {'success': false, 'message': 'Permissão de localização negada.'};
        }
      } else if (permission == LocationPermission.deniedForever) {
        return {
          'success': false,
          'message': 'Permissão de localização permanentemente negada. Ative nas configurações do dispositivo.'
        };
      }

      // Obtém a posição atual
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      // Calcula distância até o local de trabalho
      double distancia = Geolocator.distanceBetween(
          position.latitude, position.longitude, _latServico, _lonServico);

      // Verifica se está dentro do raio permitido
      if (distancia > raioPermitido) {
        return {
          'success': false,
          'message': 'Você está fora do local permitido para registro do ponto.'
        };
      }

      // Registra ponto no Firestore
      await _db.collection('pontos').add({
        'userId': userId,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'dataHora': DateTime.now().toIso8601String(),
        'distanciaServico': distancia,
      });

      return {'success': true, 'message': 'Ponto registrado com sucesso!'};
    } catch (e) {
      // Erro genérico (ex: falha no Firestore)
      return {'success': false, 'message': 'Erro ao registrar ponto: ${e.toString()}'};
    }
  }

  /// Retorna um Stream com os pontos do usuário ordenados por data (mais recentes primeiro)
  Stream<QuerySnapshot> listarPontos(String userId) {
    return _db
        .collection('pontos')
        .where('userId', isEqualTo: userId)
        .orderBy('dataHora', descending: true)
        .snapshots();
  }
}
