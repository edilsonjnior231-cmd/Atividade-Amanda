import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Para vibração
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart'; // Adicione intl no pubspec.yaml para formatar data

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: AntiFurtoSystem(),
  ));
}

class AntiFurtoSystem extends StatefulWidget {
  const AntiFurtoSystem({super.key});

  @override
  State<AntiFurtoSystem> createState() => _AntiFurtoSystemState();
}

class _AntiFurtoSystemState extends State<AntiFurtoSystem> {
  String _status = "Sistema Pronto";
  String _movimento = "Aguardando...";
  double x = 10.5; // Simulação de movimento brusco (x > 8)
  
  // Lista para o Nível 6: Registrar horário do evento
  final List<String> _historico = [];
  DateTime? _ultimaNotificacao;

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings = InitializationSettings(android: androidSettings);
    await _notificationsPlugin.initialize(initSettings);
  }

  Future<void> _dispararAlarme() async {
    // 1. Emitir Notificação
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'anti_furto_id', 'Alarme Anti-Furto',
      importance: Importance.max,
      priority: Priority.high,
    );
    await _notificationsPlugin.show(
      0, 'ALERTA DE SEGURANÇA', 'O aparelho foi movimentado!', 
      const NotificationDetails(android: androidDetails)
    );

    // 2. Vibrar Dispositivo
    HapticFeedback.vibrate();
    HapticFeedback.heavyImpact();

    // 3. Registrar Horário
    setState(() {
      String horaFormatada = DateFormat('HH:mm:ss').format(DateTime.now());
      _historico.insert(0, "Movimento em: $horaFormatada");
    });
  }

  void _checkMovement() {
    if (x > 8) {
      final agora = DateTime.now();
      // Mantendo a regra do Nível 5 (Controle de 10 segundos)
      if (_ultimaNotificacao == null || agora.difference(_ultimaNotificacao!).inSeconds >= 10) {
        _ultimaNotificacao = agora;
        setState(() => _movimento = "MOVIMENTO DETECTADO!");
        _dispararAlarme();
      }
    }
  }

  Future<void> _ativarSistema() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.notification,
    ].request();
    
    if (statuses[Permission.notification]!.isGranted) {
      setState(() => _status = "SISTEMA ATIVO");
      _checkMovement();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Nível 6 - Sistema Anti-Furto"),
        backgroundColor: Colors.redAccent,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Painel Superior
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Column(
              children: [
                Text(_status, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                const SizedBox(height: 10),
                Text("Eixo X: $x", style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                Text(_movimento, style: TextStyle(color: x > 8 ? Colors.orange : Colors.green, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: Text("LOG DE EVENTOS", style: TextStyle(letterSpacing: 2, fontSize: 12, fontWeight: FontWeight.bold)),
          ),

          // Lista de Horários (Nível 6)
          Expanded(
            child: ListView.builder(
              itemCount: _historico.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.history, color: Colors.grey),
                  title: Text(_historico[index]),
                  dense: true,
                );
              },
            ),
          ),

          // Botão de Ativação
          Padding(
            padding: const EdgeInsets.all(30.0),
            child: SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                onPressed: _ativarSistema,
                icon: const Icon(Icons.lock_outline),
                label: const Text("ATIVAR MONITORAMENTO"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
