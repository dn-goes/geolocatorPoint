import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import 'register_view.dart';
import 'home_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _auth = AuthController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  // Adiciona um estado de loading para o botão
  bool _isLoading = false;

  void _login() async {
    // Trava o botão
    setState(() => _isLoading = true);

    try {
      await _auth.login(_emailController.text, _passwordController.text);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeView()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro: ${e.toString()}')));
      }
    } finally {
      // Libera o botão, mesmo se der erro
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Pega as cores do tema (indigo)
    final Color corPrimaria = Theme.of(context).colorScheme.primary;
    final Color corPrimariaEscura = Theme.of(
      context,
    ).colorScheme.primaryContainer;

    // 1. O 'Container' é o novo widget raiz para aplicar o degradê
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            corPrimaria, // Cor indigo mais clara em cima
            corPrimariaEscura, // Cor indigo mais escura embaixo
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      // 2. O Scaffold agora é filho do Container
      child: Scaffold(
        // 3. Fundo transparente para o degradê do Container aparecer
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Login'),
          // 4. AppBar também transparente e sem sombra
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          // A cor do título (branca) já vem do tema
        ),
        // 5. Adicionado SingleChildScrollView
        //    Evita que o teclado quebre a tela (pixel overflow)
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0), // Aumenta o padding
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                // Adiciona um ícone para melhorar a estética
                const Icon(
                  Icons.lock_person_sharp,
                  color: Colors.white,
                  size: 90,
                ),
                const SizedBox(height: 40),

                // --- Campo de Email Estilizado ---
                TextField(
                  controller: _emailController,
                  style: const TextStyle(color: Colors.white), // Texto digitado
                  keyboardType: TextInputType.emailAddress,
                  decoration: _buildInputDecoration(
                    labelText: 'Email',
                    icon: Icons.email_outlined,
                  ),
                ),
                const SizedBox(height: 16),

                // --- Campo de Senha Estilizado ---
                TextField(
                  controller: _passwordController,
                  style: const TextStyle(color: Colors.white), // Texto digitado
                  decoration: _buildInputDecoration(
                    labelText: 'Senha',
                    icon: Icons.key_outlined,
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 30),

                // --- Botão de Entrar ---
                SizedBox(
                  width: double.infinity, // Botão ocupa toda a largura
                  child: ElevatedButton(
                    // Usa o estilo do tema (main.dart)
                    onPressed: _isLoading ? null : _login,
                    child: _isLoading
                        ? const SizedBox(
                            // Indicador de loading
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : const Text('Entrar'),
                  ),
                ),
                const SizedBox(height: 10),

                // --- Botão de Criar Conta ---
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegisterView()),
                  ),
                  // Estilo para o texto ficar branco e legível
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white.withOpacity(0.9),
                  ),
                  child: const Text('Criar Conta'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Widget helper para não repetir código de decoração ---
  InputDecoration _buildInputDecoration({
    required String labelText,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(color: Colors.white70),
      // Cor de fundo levemente transparente
      filled: true,
      fillColor: Colors.white.withOpacity(0.1),
      prefixIcon: Icon(icon, color: Colors.white70),
      // Borda padrão (sem linha)
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      // Borda quando focado (linha branca)
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.white),
      ),
    );
  }
}
