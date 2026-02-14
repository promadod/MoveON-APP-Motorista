import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HorarioMotoristaScreen extends StatefulWidget {
  const HorarioMotoristaScreen({super.key});

  @override
  State<HorarioMotoristaScreen> createState() => _HorarioMotoristaScreenState();
}

class _HorarioMotoristaScreenState extends State<HorarioMotoristaScreen> {
  // Cores do Design System
  final Color corPrimaria = const Color(0xFF111111);
  final Color corDestaque = const Color(0xFF00C853);

  // Lista base dos dias
  final List<String> diasSemana = [
    'Segunda-feira', 'Terça-feira', 'Quarta-feira', 
    'Quinta-feira', 'Sexta-feira', 'Sábado', 'Domingo'
  ];

  // Estrutura de dados (Map) para guardar os horários
  Map<String, dynamic> agenda = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarAgenda();
  }

  // Carrega do celular ou cria padrão
  Future<void> _carregarAgenda() async {
    final prefs = await SharedPreferences.getInstance();
    String? dadosSalvos = prefs.getString('agenda_motorista');

    if (dadosSalvos != null) {
      setState(() {
        agenda = json.decode(dadosSalvos);
        _isLoading = false;
      });
    } else {
      // Padrão inicial: Tudo aberto das 08:00 as 18:00
      Map<String, dynamic> padrao = {};
      for (var dia in diasSemana) {
        padrao[dia] = {
          'aberto': true,
          'inicio': '08:00',
          'fim': '18:00'
        };
      }
      setState(() {
        agenda = padrao;
        _isLoading = false;
      });
    }
  }

  // Salva no celular
  Future<void> _salvarAgenda() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('agenda_motorista', json.encode(agenda));
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Horários de atendimento atualizados!"), backgroundColor: Colors.green)
      );
    }
  }

  // Seletor de Hora
  Future<void> _selecionarHora(String dia, String tipo) async {
    TimeOfDay horarioAtual = _stringToTime(agenda[dia][tipo]);
    
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: horarioAtual,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(primary: corPrimaria),
          ),
          child: child!,
        );
      },
    );
    // Formata para 08:05 (sempre com 2 digitos)
    if (picked != null) {
      setState(() {
        
        final String horaFormatada = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
        agenda[dia][tipo] = horaFormatada;
      });
    }
  }

  TimeOfDay _stringToTime(String s) {
    final parts = s.split(":");
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Horários de Atendimento", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: corPrimaria,
        foregroundColor: Colors.white,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: diasSemana.length,
            itemBuilder: (context, index) {
              String dia = diasSemana[index];
              bool isAberto = agenda[dia]['aberto'];

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    children: [
                      // Cabeçalho do Card (Dia + Switch)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(dia, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
                          Switch(
                            value: isAberto,
                            activeColor: corDestaque,
                            onChanged: (val) {
                              setState(() {
                                agenda[dia]['aberto'] = val;
                              });
                            },
                          )
                        ],
                      ),
                      
                      // Só mostra os horários se estiver ABERTO
                      if (isAberto) ...[
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _botaoHora("Início", agenda[dia]['inicio'], () => _selecionarHora(dia, 'inicio')),
                            const Icon(Icons.arrow_forward, color: Colors.grey),
                            _botaoHora("Fim", agenda[dia]['fim'], () => _selecionarHora(dia, 'fim')),
                          ],
                        )
                      ] else 
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Text("Não atende neste dia", style: GoogleFonts.poppins(color: Colors.red, fontSize: 12)),
                        )
                    ],
                  ),
                ),
              );
            },
          ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        color: Colors.white,
        child: SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: _salvarAgenda,
            style: ElevatedButton.styleFrom(backgroundColor: corPrimaria, foregroundColor: Colors.white),
            child: const Text("SALVAR ALTERAÇÕES"),
          ),
        ),
      ),
    );
  }

  Widget _botaoHora(String label, String valor, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8)
            ),
            child: Text(valor, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          )
        ],
      ),
    );
  }
}