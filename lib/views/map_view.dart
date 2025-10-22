import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

// Modelo simples para localização
class LocationPoints {
  final double latitude;
  final double longitude;

  LocationPoints({required this.latitude, required this.longitude});
}

// Controller simplificado para obter posição atual
class PointController {
  Future<LocationPoints> getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Verifica se o serviço de localização está habilitado
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Serviço de localização desativado.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Permissão de localização negada.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Permissão de localização negada permanentemente.');
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    return LocationPoints(
        latitude: position.latitude, longitude: position.longitude);
  }
}

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  List<LocationPoints> listarPontos = [];
  final _pointController = PointController();
  final MapController _flutterMapController = MapController();

  bool _isLoading = false;
  String? _erro;

  void _adicionarPonto() async {
    setState(() {
      _isLoading = true;
      _erro = null;
    });

    try {
      LocationPoints novaMarcacao = await _pointController.getCurrentPosition();
      setState(() {
        listarPontos.add(novaMarcacao);
      });

      _flutterMapController.move(
          LatLng(novaMarcacao.latitude, novaMarcacao.longitude), 15);
    } catch (e) {
      setState(() {
        _erro = e.toString();
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_erro!)));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color corPrimaria = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mapa de Localização"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                corPrimaria.withOpacity(0.9),
                Colors.indigo.shade900,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _adicionarPonto,
            icon: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 3,
                    ),
                  )
                : const Icon(Icons.add_location_alt),
          ),
        ],
      ),
      body: FlutterMap(
        mapController: _flutterMapController,
        options: MapOptions(
          center: LatLng(-22.352, -47.2406),
          zoom: 11,
        ),
        children: [
          TileLayer(
            urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
            userAgentPackageName: "com.example.sa_locator.maps",
          ),
          MarkerLayer(
            markers: listarPontos
                .map(
                  (ponto) => Marker(
                    point: LatLng(ponto.latitude, ponto.longitude),
                    width: 50,
                    height: 50,
                    builder: (ctx) => Icon(
                      Icons.location_on,
                      color: corPrimaria,
                      size: 35,
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
