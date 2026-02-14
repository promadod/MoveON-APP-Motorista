import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'api_client.dart';
import 'main.dart';

class ConfiguracaoPrecoScreen extends StatefulWidget {
  const ConfiguracaoPrecoScreen({super.key});

  @override
  State<ConfiguracaoPrecoScreen> createState() => _ConfiguracaoPrecoScreenState();
}

class _ConfiguracaoPrecoScreenState extends State<ConfiguracaoPrecoScreen> {
  final TextEditingController _controllerPreco = TextEditingController();
  final TextEditingController _controllerTaxa = TextEditingController();
  final ApiClient _api = ApiClient();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  // Busca valores do servidor
  Future<void> _carregarDados() async {
    try {
      final response = await _api.dio.get('corridas/gerenciar_preco/');
      setState(() {
        _controllerPreco.text = response.data['valor'].toString();
        _controllerTaxa.text = response.data['taxa'].toString();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _controllerPreco.text = "2.0";
        _controllerTaxa.text = "0.0";
        _isLoading = false;
      });
    }
  }

  // Salva valores no servidor
  Future<void> _salvarDados() async {
    double? novoPreco = double.tryParse(_controllerPreco.text.replaceAll(',', '.'));
    double? novaTaxa = double.tryParse(_controllerTaxa.text.replaceAll(',', '.'));
    
    if (novoPreco != null && novaTaxa != null) {
      setState(() => _isLoading = true);
      try {
        await _api.dio.post('corridas/gerenciar_preco/', data: {
          'valor': novoPreco,
          'taxa': novaTaxa
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Valores atualizados com sucesso!"), backgroundColor: Colors.green)
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Erro de conexão."), backgroundColor: Colors.red)
          );
          setState(() => _isLoading = false);
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Digite valores válidos."), backgroundColor: Colors.red)
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Configurar Valores", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: corPrimaria, 
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView( 
        padding: const EdgeInsets.all(25.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Defina os valores base para cálculo da corrida.",
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 30),
            
            // --- CAMPO 1: PREÇO POR KM ---
            Text("Preço por KM (R\$)", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _controllerPreco,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixText: "R\$ ",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),

            const SizedBox(height: 30),

            // --- CAMPO 2: TAXA DE DESLOCAMENTO  ---
            Text("Taxa de Deslocamento (Fixa)", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            Text(
              "Valor fixo somado ao final para compensar sua ida até o cliente.",
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _controllerTaxa,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixText: "R\$ ",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            
            const SizedBox(height: 40),
            
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _salvarDados,
                style: ElevatedButton.styleFrom(
                  backgroundColor: corPrimaria,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("SALVAR ALTERAÇÕES"),
              ),
            )
          ],
        ),
      ),
    );
  }
}