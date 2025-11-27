import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const platform = MethodChannel('com.example.teste/usb_status');

class UsbDetectorScreen extends StatefulWidget {
  const UsbDetectorScreen({super.key});

  @override
  State<UsbDetectorScreen> createState() => _UsbDetectorScreenState();
}

class _UsbDetectorScreenState extends State<UsbDetectorScreen> {
  String _usbPeripheralStatus = 'Verificando OTG...';
  String _pcConnectionStatus = 'Verificando Conexão PC...';

  // Chama o Kotlin para verificar a conexão de Periféricos (Host Mode/OTG)
  Future<void> _checkPeripheralStatus() async {
    try {
      final bool isConnected = await platform.invokeMethod(
        'isUsbPeripheralConnected',
      );
      setState(() {
        _usbPeripheralStatus = isConnected
            ? 'PERIFÉRICO OTG CONECTADO ✅'
            : 'NENHUM PERIFÉRICO USB (OTG) ❌';
      });
    } on PlatformException catch (e) {
      setState(() {
        _usbPeripheralStatus = "Erro na detecção OTG: ${e.message}";
      });
    }
  }

  // Chama o Kotlin para verificar a conexão com o PC (Client Mode)
  Future<void> _checkPcStatus() async {
    try {
      final bool isConnected = await platform.invokeMethod('isPcConnected');
      setState(() {
        _pcConnectionStatus = isConnected
            ? 'CONECTADO AO PC (Dados/ADB) ✅'
            : 'NÃO CONECTADO AO PC (Ou só carregando) ❌';
      });
    } on PlatformException catch (e) {
      setState(() {
        _pcConnectionStatus = "Erro na detecção PC: ${e.message}";
      });
    }
  }

  void _checkAllStatus() {
    _checkPeripheralStatus();
    _checkPcStatus();
  }

  Future<void> openDeveloperSettingsScreen() async {
    try {
      await platform.invokeMethod('openDeveloperSettings');

      // Alerta o usuário sobre o que ele precisa fazer
      // Este é o momento ideal para dar instruções claras.
      print(
        'Tela de Opções do Desenvolvedor aberta. Peça ao usuário para desabilitar a opção.',
      );
    } on PlatformException catch (e) {
      print("Falha ao abrir configurações: ${e.message}");
    }
  }

  Future<void> handleAdbStatus(BuildContext context) async {
    // 2. Se a função ADB estiver sendo usada, verifica se a chave mestra está ligada
    final bool isDevModeActive = await platform.invokeMethod(
      'isDeveloperModeActive',
    );

    if (isDevModeActive) {
      // ✅ CASO ALVO: Modo Desenvolvedor ATIVO e ADB sendo usado.
      // Navega para a tela para que o usuário DESATIVE a opção.
      await openDeveloperSettingsScreen();
      // Mostre um diálogo instruindo o usuário a DESABILITAR a chave ADB
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Inativo")));
    }
  }

  @override
  void initState() {
    super.initState();
    _checkAllStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detector de Conexões USB'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // Status de Periférico (OTG)
            _buildStatusCard('Modo Host/OTG', _usbPeripheralStatus),
            const SizedBox(height: 20),
            // Status de PC (Client)
            _buildStatusCard('Modo Cliente/PC', _pcConnectionStatus),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: _checkAllStatus,
              icon: const Icon(Icons.refresh),
              label: const Text('Verificar Status Novamente'),
            ),
            SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () => handleAdbStatus(context),
              icon: const Icon(Icons.refresh),
              label: const Text('verify'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(String title, String status) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              status,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: status.contains('❌')
                    ? Colors.red.shade700
                    : Colors.green.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: UsbDetectorScreen());
  }
}
