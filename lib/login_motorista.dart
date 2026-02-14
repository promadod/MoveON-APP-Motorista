import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main.dart';
import 'cadastro_motorista.dart';

class LoginMotoristaScreen extends StatefulWidget {
  const LoginMotoristaScreen({super.key});

  @override
  State<LoginMotoristaScreen> createState() => _LoginMotoristaScreenState();
}

class _LoginMotoristaScreenState extends State<LoginMotoristaScreen> {
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _isLoading = false;

  // Função simulada de login
  void _fazerLogin() async {
    setState(() => _isLoading = true);

    // Simula um delay de rede de 1.5 segundos
    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      setState(() => _isLoading = false);
      // Navega para o Painel Principal
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const TelaPrincipalMotorista()),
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
              'assets/fundo_login.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                
                return Container(color: const Color(0xFF111111));
              },
            ),
          ),

          
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.6),
            ),
          ),

          
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  
                  
                  Text(
                    "MoveON",
                    style: GoogleFonts.poppins(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    "Driver Private",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.white70,
                      letterSpacing: 5,
                    ),
                  ),
                  
                  const SizedBox(height: 50),

                  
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
                            Text(
                              "Bem-vindo, Motorista",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600
                              ),
                            ),
                            const SizedBox(height: 20),

                            // CAMPO EMAIL/CPF
                            TextField(
                              controller: _emailController,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.person, color: Colors.white70),
                                hintText: "Email ou CPF",
                                hintStyle: const TextStyle(color: Colors.white54),
                                filled: true,
                                fillColor: Colors.black.withOpacity(0.3),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 15),

                            // CAMPO SENHA
                            TextField(
                              controller: _senhaController,
                              obscureText: true,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.lock, color: Colors.white70),
                                hintText: "Sua Senha",
                                hintStyle: const TextStyle(color: Colors.white54),
                                filled: true,
                                fillColor: Colors.black.withOpacity(0.3),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none
                                ),
                              ),
                            ),

                            const SizedBox(height: 30),

                            // BOTÃO ENTRAR
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _fazerLogin,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: corDestaque,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)
                                  )
                                ),
                                child: _isLoading 
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : Text("ACESSAR CONTA", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                  
                  // LINKS DE AJUDA
                  TextButton(
                    onPressed: () {},
                    child: Text("Esqueci minha senha", style: GoogleFonts.poppins(color: Colors.white70)),
                  ),
                  
                  // --- BOTÃO DE CADASTRO  ---
                  TextButton(
                    onPressed: () {
                      
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CadastroMotoristaScreen()),
                      );
                    },
                    child: Text("Quero ser parceiro MoveON", style: GoogleFonts.poppins(color: corDestaque, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}