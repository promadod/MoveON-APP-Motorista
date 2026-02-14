import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';
import 'horario_screen.dart';
import 'preco_screen.dart';
import 'config_modo.dart';
import 'login_motorista.dart';

// --- DESIGN Sistema (CORES PADRÃO) ---
const Color corPrimaria = Color(0xFF111111); 
const Color corDestaque = Color(0xFF00C853); 
const Color corFundo = Color(0xFFF5F5F5);    

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      primaryColor: corPrimaria,
      scaffoldBackgroundColor: corFundo,
      appBarTheme: const AppBarTheme(
        backgroundColor: corPrimaria,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: corPrimaria,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    ),
    
    home: const LoginMotoristaScreen(), 
  ));
}

// ============================================================================
// ESTRUTURA PRINCIPAL
// ============================================================================
class TelaPrincipalMotorista extends StatefulWidget {
  const TelaPrincipalMotorista({super.key});

  @override
  State<TelaPrincipalMotorista> createState() => _TelaPrincipalMotoristaState();
}

class _TelaPrincipalMotoristaState extends State<TelaPrincipalMotorista> {
  int _indiceAtual = 0;

  final List<Widget> _telas = [
    const DashboardCorridas(), 
    const HistoricoScreen(),   
    const GanhosScreen(),      
    const MenuScreen(),        
  ];

  final List<String> _titulos = ["MoveOn APP", "Histórico", "Financeiro", "Menu"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_indiceAtual], style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      
      body: _telas[_indiceAtual],

      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          currentIndex: _indiceAtual,
          onTap: (index) => setState(() => _indiceAtual = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: corPrimaria,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: GoogleFonts.poppins(fontSize: 12),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.map_outlined), activeIcon: Icon(Icons.map), label: "Corridas"),
            BottomNavigationBarItem(icon: Icon(Icons.history_outlined), activeIcon: Icon(Icons.history), label: "Histórico"),
            BottomNavigationBarItem(icon: Icon(Icons.attach_money), activeIcon: Icon(Icons.monetization_on), label: "Ganhos"),
            BottomNavigationBarItem(icon: Icon(Icons.menu), label: "Menu"),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// TELA 0: DASHBOARD
// ============================================================================
class DashboardCorridas extends StatefulWidget {
  const DashboardCorridas({super.key});

  @override
  State<DashboardCorridas> createState() => _DashboardCorridasState();
}

class _DashboardCorridasState extends State<DashboardCorridas> with SingleTickerProviderStateMixin {
  final ApiClient _api = ApiClient();
  late TabController _tabController;
  Timer? _timerPolling;
  
  List<dynamic> _novasSolicitacoes = [];
  List<dynamic> _agendamentos = [];
  List<dynamic> _corridasAtivas = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _buscarCorridas();
    _timerPolling = Timer.periodic(const Duration(seconds: 5), (timer) => _buscarCorridas(silent: true));
  }

  @override
  void dispose() {
    _timerPolling?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _buscarCorridas({bool silent = false}) async {
    try {
      final response = await _api.dio.get('corridas/');
      final listaTotal = response.data as List;

      if (mounted) {
        setState(() {
          _novasSolicitacoes = listaTotal.where((c) => c['status'] == 'SOLICITADO' && c['data_agendamento'] == null).toList();
          _agendamentos = listaTotal.where((c) => c['data_agendamento'] != null && (c['status'] == 'SOLICITADO' || c['status'] == 'ACEITO')).toList();
          _corridasAtivas = listaTotal.where((c) => c['status'] == 'EM_ANDAMENTO' || (c['status'] == 'ACEITO' && c['data_agendamento'] == null)).toList();
        });
      }
    } catch (e) {
      print("Erro ao buscar: $e");
    }
  }

  void _atualizarStatus(int id, String novoStatus) async {
    try {
      await _api.dio.patch('corridas/$id/atualizar_status/', data: {'status': novoStatus});
      await _buscarCorridas();
      
      if (novoStatus == 'EM_ANDAMENTO') {
        _tabController.animateTo(2); 
      }
      
      if (mounted) {
        if (novoStatus == 'CANCELADO') {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Corrida rejeitada."), backgroundColor: Colors.red));
        } else if (novoStatus == 'ACEITO') {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Corrida aceita!"), backgroundColor: corDestaque));
        }
      }
    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Erro ao atualizar.")));
    }
  }

  void _abrirNavegacao(String lat, String long, String app) async {
    Uri url = app == 'waze' 
        ? Uri.parse("https://waze.com/ul?ll=$lat,$long&navigate=yes")
        : Uri.parse("google.navigation:q=$lat,$long");
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
       if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Erro ao abrir mapa.")));
    }
  }

  void _mostrarPagamento(dynamic corrida) async {
    final prefs = await SharedPreferences.getInstance();
    String chavePix = prefs.getString('chave_pix') ?? "";

    if (chavePix.isEmpty) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Configure sua chave Pix no Menu!"), backgroundColor: Colors.red));
      return;
    }

    String dadosPix = "Chave: $chavePix\nValor: R\$ ${corrida['valor_cobrado']}";

    if(mounted) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (ctx) {
          return Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Cobrar Corrida", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text("Valor: R\$ ${corrida['valor_cobrado']}", style: GoogleFonts.poppins(fontSize: 36, color: corDestaque, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                QrImageView(data: dadosPix, version: QrVersions.auto, size: 220.0),
                const SizedBox(height: 20),
                Text("Chave Pix: $chavePix", style: GoogleFonts.poppins(color: Colors.grey)),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _atualizarStatus(corrida['id'], 'CONCLUIDO');
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: corDestaque),
                    child: const Text("PAGAMENTO RECEBIDO", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: corPrimaria,
          child: TabBar(
            controller: _tabController,
            indicatorColor: corDestaque,
            labelColor: corDestaque,
            unselectedLabelColor: Colors.white,
            labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            tabs: const [
              Tab(text: "NOVAS"),
              Tab(text: "AGENDADOS"),
              Tab(text: "EM ROTA"),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildLista(_novasSolicitacoes, "novas"),
              _buildLista(_agendamentos, "agendados"),
              _buildLista(_corridasAtivas, "rota"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLista(List<dynamic> lista, String tipo) {
    if (lista.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 50, color: Colors.grey[300]),
            const SizedBox(height: 10),
            Text("Sem corridas aqui.", style: GoogleFonts.poppins(color: Colors.grey)),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: lista.length,
      itemBuilder: (ctx, i) {
        final item = lista[i];
        bool jaAceito = item['status'] == 'ACEITO';

        Widget widgetData = const SizedBox();
        if (tipo == "agendados") {
          DateTime data = DateTime.parse(item['data_agendamento']).toLocal();
          String dataFormatada = DateFormat('dd/MM - HH:mm').format(data);
          
          widgetData = Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            
            decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(15)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.access_time, size: 16, color: Colors.white),
                const SizedBox(width: 5),
                Text("Agendado para: $dataFormatada", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
          );
        }

        Widget botaoAcao = const SizedBox();
        if (tipo == "novas") {
          botaoAcao = Row(
            children: [
              Expanded(child: OutlinedButton(onPressed: () => _atualizarStatus(item['id'], 'CANCELADO'), style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)), child: const Text("RECUSAR"))),
              const SizedBox(width: 10),
              Expanded(child: ElevatedButton(onPressed: () => _atualizarStatus(item['id'], 'ACEITO'), style: ElevatedButton.styleFrom(backgroundColor: corPrimaria), child: const Text("ACEITAR"))),
            ],
          );
        } else if (tipo == "agendados") {
          if (!jaAceito) {
             botaoAcao = Row(
               children: [
                 
                 Expanded(
                   child: ElevatedButton(
                     onPressed: () => _atualizarStatus(item['id'], 'CANCELADO'), 
                     style: ElevatedButton.styleFrom(
                       backgroundColor: Colors.red, 
                       foregroundColor: Colors.white
                     ), 
                     child: const Text("REJEITAR")
                   )
                 ),
                 const SizedBox(width: 10),
                 Expanded(child: ElevatedButton(onPressed: () => _atualizarStatus(item['id'], 'ACEITO'), style: ElevatedButton.styleFrom(backgroundColor: corDestaque), child: const Text("CONFIRMAR"))),
               ],
             );
          } else {
             botaoAcao = SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => _atualizarStatus(item['id'], 'EM_ANDAMENTO'), style: OutlinedButton.styleFrom(side: const BorderSide(color: corPrimaria), foregroundColor: corPrimaria, padding: const EdgeInsets.symmetric(vertical: 15)), child: const Text("INICIAR CORRIDA AGORA")));
          }
        } else if (tipo == "rota") {
          botaoAcao = Column(children: [
             Row(children: [
               Expanded(child: ElevatedButton.icon(onPressed: () => _abrirNavegacao(item['destino_lat'], item['destino_long'], 'waze'), icon: const Icon(Icons.near_me, color: Colors.white), label: const Text("Waze"), style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[600], foregroundColor: Colors.white))),
               const SizedBox(width: 10),
               Expanded(child: ElevatedButton.icon(onPressed: () => _abrirNavegacao(item['destino_lat'], item['destino_long'], 'google'), icon: const Icon(Icons.map, color: Colors.white), label: const Text("Maps"), style: ElevatedButton.styleFrom(backgroundColor: Colors.green[600], foregroundColor: Colors.white))),
             ]),
             const SizedBox(height: 10),
             SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => _mostrarPagamento(item), style: ElevatedButton.styleFrom(backgroundColor: corPrimaria), child: const Text("FINALIZAR CORRIDA")))
          ]);
        }

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.only(bottom: 15),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              widgetData,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(item['cliente_nome'], style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: corDestaque.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text("R\$ ${item['valor_cobrado']}", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: corDestaque)),
                  )
                ],
              ),
              const Divider(height: 25),
              _itemEndereco(Icons.circle, Colors.blue, "De", item['origem_texto']),
              const SizedBox(height: 10),
              _itemEndereco(Icons.square, Colors.black, "Para", item['destino_texto']),
              const SizedBox(height: 20),
              botaoAcao
            ]),
          ),
        );
      },
    );
  }

  Widget _itemEndereco(IconData icon, Color color, String label, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
              Text(text, style: GoogleFonts.poppins(fontSize: 14)),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// TELA 1: HISTÓRICO
// ============================================================================
class HistoricoScreen extends StatefulWidget {
  const HistoricoScreen({super.key});

  @override
  State<HistoricoScreen> createState() => _HistoricoScreenState();
}

class _HistoricoScreenState extends State<HistoricoScreen> {
  final ApiClient _api = ApiClient();
  List<dynamic> _historico = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarHistorico();
  }

  Future<void> _carregarHistorico() async {
    try {
      final response = await _api.dio.get('corridas/');
      final lista = response.data as List;
      if (mounted) {
        setState(() {
          _historico = lista.where((c) => c['status'] == 'CONCLUIDO').toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  void _abrirWhatsApp(String numero) async {
    final url = Uri.parse("https://wa.me/55$numero");
    launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_historico.isEmpty) return const Center(child: Text("Nenhuma corrida finalizada."));

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: _historico.length,
      itemBuilder: (ctx, i) {
        final item = _historico[i];
        DateTime data = DateTime.parse(item['data_solicitacao']).toLocal();
        String dataStr = DateFormat('dd/MM/yyyy HH:mm').format(data);

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.only(bottom: 15),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(dataStr, style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12)),
                    Text("R\$ ${item['valor_cobrado']}", style: GoogleFonts.poppins(color: corDestaque, fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(item['cliente_nome'], style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
                const Divider(height: 20),
                Row(children: [const Icon(Icons.circle, size: 8, color: Colors.blue), const SizedBox(width: 8), Expanded(child: Text(item['origem_texto'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)))]),
                const SizedBox(height: 5),
                Row(children: [const Icon(Icons.square, size: 8, color: Colors.black), const SizedBox(width: 8), Expanded(child: Text(item['destino_texto'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)))]),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.message, size: 18),
                    label: const Text("Whatsapp do Cliente"),
                    onPressed: () => _abrirWhatsApp(item['cliente_whatsapp']),
                    style: OutlinedButton.styleFrom(foregroundColor: corDestaque, side: const BorderSide(color: corDestaque)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// TELA 2: GANHOS
// ============================================================================
class GanhosScreen extends StatefulWidget {
  const GanhosScreen({super.key});

  @override
  State<GanhosScreen> createState() => _GanhosScreenState();
}

class _GanhosScreenState extends State<GanhosScreen> {
  final ApiClient _api = ApiClient();
  String _filtro = "Hoje"; 
  double _totalGanhos = 0.0;
  int _totalCorridas = 0;

  @override
  void initState() {
    super.initState();
    _calcularGanhos();
  }

  Future<void> _calcularGanhos() async {
    try {
      final response = await _api.dio.get('corridas/');
      final lista = (response.data as List).where((c) => c['status'] == 'CONCLUIDO').toList();
      DateTime agora = DateTime.now();
      List<dynamic> filtradas = [];

      for (var item in lista) {
        DateTime dataCorrida = DateTime.parse(item['data_solicitacao']).toLocal();
        bool incluir = false;
        if (_filtro == "Hoje") {
          incluir = dataCorrida.day == agora.day && dataCorrida.month == agora.month && dataCorrida.year == agora.year;
        } else if (_filtro == "Semana") {
          incluir = dataCorrida.isAfter(agora.subtract(const Duration(days: 7)));
        } else if (_filtro == "Mês") {
          incluir = dataCorrida.month == agora.month && dataCorrida.year == agora.year;
        }
        if (incluir) filtradas.add(item);
      }

      double soma = 0;
      for (var f in filtradas) soma += double.parse(f['valor_cobrado'].toString());

      if(mounted) {
        setState(() {
          _totalGanhos = soma;
          _totalCorridas = filtradas.length;
        });
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)]),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _filtro,
                isExpanded: true,
                items: ["Hoje", "Semana", "Mês"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) {
                  setState(() => _filtro = v!);
                  _calcularGanhos();
                },
              ),
            ),
          ),
          const SizedBox(height: 30),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: corPrimaria,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))]
            ),
            child: Column(
              children: [
                Text("Ganhos ($_filtro)", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 10),
                Text("R\$ ${_totalGanhos.toStringAsFixed(2)}", style: GoogleFonts.poppins(color: corDestaque, fontSize: 40, fontWeight: FontWeight.bold)),
                const Divider(color: Colors.white24, height: 30),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.local_taxi, color: Colors.white, size: 20), const SizedBox(width: 10), Text("$_totalCorridas corridas realizadas", style: GoogleFonts.poppins(color: Colors.white))])
              ],
            ),
          )
        ],
      ),
    );
  }
}

// ============================================================================
// TELA 3: MENU / CONFIGURAÇÕES
// ============================================================================
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _controller = TextEditingController();
  // --- NOME DO MOTORISTA  ---
  String _nomeMotorista = "Motorista"; 

  @override
  void initState() {
    super.initState();
    _carregarDadosUsuario();
  }

  // --- CARREGA O NOME E O PIX ---
  void _carregarDadosUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _controller.text = prefs.getString('chave_pix') ?? "";
      _nomeMotorista = prefs.getString('motorista_nome') ?? "Motorista";
    });
  }

  void _salvarPix() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('chave_pix', _controller.text);
    if(mounted) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Chave Pix Salva com Sucesso!")));
    }
  }

  // --- FUNÇÃO DE LOGOUT ---
  void _fazerLogout() async {
    
    
    Navigator.pushAndRemoveUntil(
      context, 
      MaterialPageRoute(builder: (_) => const LoginMotoristaScreen()), 
      (route) => false 
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: CircleAvatar(radius: 40, backgroundColor: Colors.black12, child: Icon(Icons.person, size: 40, color: corPrimaria))),
          const SizedBox(height: 10),
          
          // --- EXIBE O NOME DINÂMICO ---
          Center(child: Text(_nomeMotorista, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold))),
          Center(child: Text("Configurações", style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey))),
          const SizedBox(height: 30),

          // --- BOTÃO DE CONFIGURAR PREÇO ---
          ListTile(
            leading: const Icon(Icons.price_change, color: corPrimaria),
            title: Text("Configurar Preço/Km", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ConfiguracaoPrecoScreen()));
            },
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey[300]!)),
          ),
          const SizedBox(height: 10),

          // --- BOTÃO DE HORÁRIOS ---
          ListTile(
            leading: const Icon(Icons.access_time, color: corPrimaria),
            title: Text("Horários de Atendimento", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const HorarioMotoristaScreen()));
            },
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey[300]!)),
          ),
          const SizedBox(height: 20),

          // --- Botao de modulo de trabalho --- 
          ListTile(
            leading: const Icon(Icons.settings_remote, color: corPrimaria),
            title: Text("Modo de Trabalho", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ConfigModoScreen()));
            },
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey[300]!)),
          ),
          
          const SizedBox(height: 20),
          
          // --- PAGAMENTO RECOLHÍVEL ---
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey[300]!)),
            child: ExpansionTile(
              leading: const Icon(Icons.pix, color: corPrimaria),
              title: Text("Chave Pix (Pagamento)", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              childrenPadding: const EdgeInsets.all(20),
              children: [
                TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: "CPF, Email ou Aleatória",
                    labelText: "Sua Chave Pix",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _salvarPix,
                    child: const Text("SALVAR CHAVE"),
                  ),
                )
              ],
            ),
          ),
          
          const SizedBox(height: 30),
          Text("Sobre", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text("Versão do App"),
              subtitle: Text("1.0.0 (Oneira Tech)"),
            ),
          ),

          const SizedBox(height: 30),

          // --- BOTÃO DE LOGOUT ---
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _fazerLogout,
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text("SAIR DO APP", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}