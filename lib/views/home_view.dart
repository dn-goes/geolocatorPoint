import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart'; // Pacote para exibir mapas
import 'package:latlong2/latlong.dart'; // Pacote para trabalhar com coordenadas Lat/Lng
import 'package:intl/intl.dart'; // Pacote para formatar datas
import 'package:geolocator/geolocator.dart'; // Pacote para geolocalização
import '../controllers/auth_controller.dart'; // Controller de autenticação
import '../controllers/point_controller.dart'; // Controller para registrar pontos
import '../models/location_points.dart'; // Modelo de pontos de localização
import 'history_view.dart'; // Tela de histórico de pontos

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final auth = AuthController(); // Instancia do AuthController
  final pointController = PointController(); // Instancia do PointController
  final flutterMapController = MapController(); // Controlador do FlutterMap

  LocationPoints? userPosition; // Posição atual do usuário (inicialmente nula)

  // Ponto da empresa em Limeira (SP) - referência para validação de ponto
  final LocationPoints companyPosition = LocationPoints(
    latitude: -22.5645,
    longitude: -47.4006,
    dataHora: '',
    tipo: 'empresa',
  );

  Stream<Position>? _positionStream; // Stream para ouvir mudanças de posição

  @override
  void initState() {
    super.initState();
    _initLocationStream(); // Inicializa o rastreamento de localização
  }

  // Inicializa o stream de localização
  void _initLocationStream() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return; // Se o GPS estiver desligado, sai

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return; // Se usuário negar, sai
    }

    // Stream que atualiza a posição do usuário a cada 5 metros
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    );

    // Ouve a stream de posição
    _positionStream!.listen((Position pos) {
      setState(() {
        userPosition = LocationPoints(
          latitude: pos.latitude,
          longitude: pos.longitude,
          dataHora: DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now()),
        );
      });

      // Move o mapa para a posição atual do usuário
      flutterMapController.move(
        LatLng(pos.latitude, pos.longitude),
        flutterMapController.zoom,
      );
    });
  }

  // Função para registrar ponto com validação de distância
  Future<void> registerPoint() async {
    final user = auth.currentUser; // Pega o usuário logado
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usuário não logado')),
      );
      return;
    }

    if (userPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Localização não disponível')),
      );
      return;
    }

    // Calcula a distância entre usuário e empresa
    final distancia = Geolocator.distanceBetween(
      userPosition!.latitude,
      userPosition!.longitude,
      companyPosition.latitude,
      companyPosition.longitude,
    );

    if (distancia > 100) {
      // Se usuário estiver a mais de 100 metros, não registra
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Você está fora do serviço. Ponto não registrado.'),
        ),
      );
      return;
    }

    try {
      // Registra o ponto via PointController
      final result = await pointController.registrarPonto(user.uid);

      final pos = result['position'];
      final distancia = result['distanciaServico'];

      setState(() {
        userPosition = LocationPoints(
          latitude: pos.latitude,
          longitude: pos.longitude,
          dataHora: DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now()),
        );
      });

      // Mostra SnackBar com informações do ponto registrado
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Ponto registrado!\n'
            'Latitude: ${pos.latitude}\n'
            'Longitude: ${pos.longitude}\n'
            'Distância do serviço: ${distancia.toStringAsFixed(2)} m\n'
            'Data/Hora: ${userPosition!.dataHora}',
          ),
          duration: const Duration(seconds: 5),
        ),
      );

      // Move o mapa para o ponto registrado
      flutterMapController.move(LatLng(pos.latitude, pos.longitude), 16);
    } catch (e) {
      // Caso ocorra erro ao registrar ponto
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao registrar ponto: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bater Ponto'),
        actions: [
          // Botão para logout
          IconButton(
            onPressed: () {
              auth.logout();
              Navigator.pop(context); // Volta para a tela anterior
            },
            icon: const Icon(Icons.exit_to_app),
          ),
        ],
      ),
      body: Column(
        children: [
          // Mapa ocupa 3 partes da tela
          Expanded(
            flex: 3,
            child: FlutterMap(
              mapController: flutterMapController,
              options: MapOptions(
                center: userPosition != null
                    ? LatLng(userPosition!.latitude, userPosition!.longitude)
                    : LatLng(companyPosition.latitude, companyPosition.longitude),
                zoom: 16,
              ),
              children: [
                // Camada de tiles do OpenStreetMap
                TileLayer(
                  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  userAgentPackageName: 'com.example.somativafinal',
                ),
                // Camada de marcadores
                MarkerLayer(
                  markers: [
                    // Marcador da empresa
                    Marker(
                      point: LatLng(companyPosition.latitude, companyPosition.longitude),
                      width: 50,
                      height: 50,
                      child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                    ),
                    // Marcador do usuário
                    if (userPosition != null)
                      Marker(
                        point: LatLng(userPosition!.latitude, userPosition!.longitude),
                        width: 50,
                        height: 50,
                        child: const Icon(Icons.person_pin_circle, color: Colors.blue, size: 40),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Botão para registrar ponto
          ElevatedButton.icon(
            icon: const Icon(Icons.access_time),
            label: const Text('Registrar Ponto'),
            onPressed: registerPoint,
          ),
          const SizedBox(height: 10),
          // Botão flutuante para acessar histórico de pontos
          FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryView()),
              );
            },
            child: const Icon(Icons.history),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
