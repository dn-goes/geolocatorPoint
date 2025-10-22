import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // import do arquivo gerado
import 'views/login_view.dart';

void main() async {
  // Garante que os bindings do Flutter sejam inicializados
  // antes de qualquer código assíncrono (como o Firebase) ser executado.
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa o Firebase usando as opções padrão para a plataforma atual
  // (geradas pelo FlutterFire CLI).
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Inicia o aplicativo Flutter.
  runApp(const MyApp());
}

// MyApp é o widget raiz do seu aplicativo.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Registro de Ponto',
      // Remove o banner "DEBUG" do canto superior direito.
      debugShowCheckedModeBanner: false,

      // --- 🎨 INÍCIO DA ATUALIZAÇÃO DO TEMA ---
      theme: ThemeData(
        // Habilita o uso do Material 3 (M3), que oferece
        // componentes mais modernos e adaptativos.
        useMaterial3: true,

        // 'colorSchemeSeed' é a forma moderna do M3 de criar uma paleta de cores.
        // Ao definir uma cor "semente" (como Colors.indigo), o Flutter
        // gera automaticamente uma paleta de cores harmoniosa (clara, escura,
        // primária, secundária, etc.) baseada nessa cor.
        // Indigo é um tom de azul-roxo que costuma ser bem elegante.
        colorSchemeSeed: Colors.indigo,

        // Define um fundo "off-white" (branco-acinzentado) muito leve.
        // É mais suave para os olhos do que o branco puro (Colors.white).
        scaffoldBackgroundColor: Colors.grey[50],

        // Define o estilo padrão para todas as AppBars do aplicativo.
        appBarTheme: const AppBarTheme(
          // A cor de fundo (backgroundColor) será definida automaticamente
          // pelo 'colorSchemeSeed' (será um tom de indigo).

          // 'foregroundColor' define a cor do título e dos ícones na AppBar.
          // Definimos como branco para contrastar bem com o fundo indigo.
          foregroundColor: Colors.white,

          // Centraliza o título da AppBar por padrão em todas as plataformas.
          centerTitle: true,

          // Uma leve elevação para dar um destaque sutil.
          elevation: 2.0,
        ),

        // Define o estilo padrão para todos os ElevatedButtons.
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            // O 'colorSchemeSeed' também definirá o 'backgroundColor' (indigo)
            // e o 'foregroundColor' (branco) dos botões automaticamente.

            // Adicionamos um preenchimento (padding) para tornar os botões
            // um pouco maiores e mais fáceis de tocar.
            padding: const EdgeInsets.symmetric(
              vertical: 16.0,
              horizontal: 24.0,
            ),

            // Adicionamos bordas arredondadas para um visual mais suave.
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
          ),
        ),
      ),
      // --- FIM DA ATUALIZAÇÃO DO TEMA ---

      // Define a tela inicial do aplicativo.
      home: const LoginView(),
    );
  }
}
