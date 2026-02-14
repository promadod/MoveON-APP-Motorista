import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'api_client.dart';
import 'main.dart';

class ConfigModoScreen extends StatefulWidget {
  const ConfigModoScreen({super.key});

  @override
  State<ConfigModoScreen> createState() => _ConfigModoScreenState();
}

class _ConfigModoScreenState extends State<ConfigModoScreen> {
  final ApiClient _api = ApiClient();
  bool _aceitaImediatas = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _buscarStatus();
  }

  // 1. Busca como está configurado no servidor
  Future<void> _buscarStatus() async {
    try {
      final response = await _api.dio.get('corridas/status_imediato/');
      setState(() {
        _aceitaImediatas = response.data['ativo'];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // 2. Envia a alteração para o servidor
  Future<void> _alterarStatus(bool valor) async {
    setState(() {
      _aceitaImediatas = valor;
    });

    try {
      await _api.dio.post('corridas/status_imediato/', data: {'ativo': valor});
      if (mounted) {
        String msg = valor ? "Agora você recebe chamadas imediatas!" : "Modo APENAS AGENDAMENTO ativado!";
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: valor ? Colors.green : Colors.orange));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Erro ao salvar configuração."), backgroundColor: Colors.red));
      //3. Reverte se der erro
      setState(() => _aceitaImediatas = !valor);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Modo de Trabalho", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: corPrimaria,
        foregroundColor: Colors.white,
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Icon(Icons.flash_on, size: 50, color: Colors.amber),
                          const SizedBox(height: 15),
                          Text(
                            "Corridas Imediatas",
                            style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _aceitaImediatas 
                                ? "O botão 'Chamar Agora' está VISÍVEL para os clientes."
                                : "O botão 'Chamar Agora' está OCULTO. Clientes só podem agendar.",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 25),
                          
                          // O SWITCH GRANDE
                          Transform.scale(
                            scale: 1.5,
                            child: Switch(
                              value: _aceitaImediatas,
                              activeColor: corDestaque,
                              onChanged: _alterarStatus,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _aceitaImediatas ? "ATIVADO" : "DESATIVADO",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold, 
                              color: _aceitaImediatas ? Colors.green : Colors.red
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}