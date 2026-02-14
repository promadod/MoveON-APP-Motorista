import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart'; 

class CadastroMotoristaScreen extends StatefulWidget {
  const CadastroMotoristaScreen({super.key});

  @override
  State<CadastroMotoristaScreen> createState() => _CadastroMotoristaScreenState();
}

class _CadastroMotoristaScreenState extends State<CadastroMotoristaScreen> {
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _zapController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _isLoading = false;

  void _fazerCadastro() async {
    if (_nomeController.text.isEmpty || _emailController.text.isEmpty || _senhaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Preencha todos os campos!")));
      return;
    }

    setState(() => _isLoading = true);

    // --- SALVANDO O NOME NO CELULAR ---
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('motorista_nome', _nomeController.text);
    

    await Future.delayed(const Duration(seconds: 2)); 

    if (mounted) {
      setState(() => _isLoading = false);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const TelaPrincipalMotorista()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/fundo_login.jpg', 
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: const Color(0xFF111111));
              },
            ),
          ),
          Positioned.fill(child: Container(color: Colors.black.withOpacity(0.6))),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(30),
              child: Column(
                children: [
                  Text("Nova Conta", style: GoogleFonts.poppins(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 10),
                  Text("Junte-se ao time MoveON", style: GoogleFonts.poppins(color: Colors.white70)),
                  const SizedBox(height: 30),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: Column(
                          children: [
                            _buildCampo("Nome Completo", _nomeController, Icons.person),
                            const SizedBox(height: 15),
                            _buildCampo("Email", _emailController, Icons.email, type: TextInputType.emailAddress),
                            const SizedBox(height: 15),
                            _buildCampo("WhatsApp (Celular)", _zapController, Icons.phone, type: TextInputType.phone),
                            const SizedBox(height: 15),
                            _buildCampo("Criar Senha", _senhaController, Icons.lock, isSenha: true),
                            const SizedBox(height: 30),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _fazerCadastro,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: corDestaque,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                                ),
                                child: _isLoading 
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : Text("CRIAR CONTA", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text("Já tenho conta? Fazer Login", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCampo(String label, TextEditingController controller, IconData icon, {bool isSenha = false, TextInputType type = TextInputType.text}) {
    return TextField(
      controller: controller,
      obscureText: isSenha,
      keyboardType: type,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.white70),
        hintText: label,
        hintStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: Colors.black.withOpacity(0.3),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }
}