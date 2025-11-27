package com.example.teste
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.hardware.usb.UsbManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    
    // Define o nome do canal de comunicação (chave única)
    private val CHANNEL = "com.example.teste/usb_status" 

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
            when (call.method) {
                // 1. Detecção de Periférico USB (Modo Host/OTG)
                "isUsbPeripheralConnected" -> {
                    val isConnected = checkUsbPeripheralConnection()
                    result.success(isConnected) 
                }
                // 2. Detecção de Conexão com PC (Modo Client/ADB/MTP)
                "isPcConnected" -> {
                    val isConnectedToPc = checkPcConnectionStatus()
                    result.success(isConnectedToPc)
                }
                "openDeveloperSettings" -> { // Novo método
                    openDeveloperSettings()
                    result.success(true) // Confirma que a Intent foi enviada
                }
                "isDeveloperModeActive" -> { // Novo ponto de chamada
                    val isActive = isDeveloperModeEnabled()
                    result.success(isActive)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    /**
     * 1. Detecção de Periférico USB (Host Mode/OTG)
     * Verifica se há algum dispositivo periférico USB (câmera, teclado, pendrive, etc.)
     * conectado ao celular, agindo como Host.
     */
    private fun checkUsbPeripheralConnection(): Boolean {
        // Obtém o serviço de USB do sistema
        val manager = getSystemService(Context.USB_SERVICE) as UsbManager

        // Se a lista de dispositivos não estiver vazia, há um periférico conectado.
        return manager.deviceList.isNotEmpty()
    }

    /**
     * 2. Detecção de Conexão com PC (Client Mode/ADB/MTP)
     * Verifica se o celular está conectado a um PC e se alguma função de dados 
     * (MTP ou ADB) está ativa.
     */
/**
     * 2. Detecção de Conexão com PC (Client Mode/ADB/MTP)
     * Verifica se o celular está conectado a um PC e se alguma função de dados 
     * (MTP ou ADB) está ativa.
     */
    private fun checkPcConnectionStatus(): Boolean {
        // Usa o Intent do sistema para obter o estado atual do USB
        // CORREÇÃO: Usar a string literal para a AÇÃO
        val intent = registerReceiver(null, IntentFilter("android.hardware.usb.action.USB_STATE"))
        
        // Verifica se o USB está fisicamente conectado
        // CORREÇÃO: Usar a string literal para o EXTRA
        val isUsbConnected = intent?.getBooleanExtra("connected", false) ?: false 

        // Verifica se o modo de transferência de arquivos (MTP) está ativo
        val isMtpEnabled = intent?.getBooleanExtra("mtp", false) ?: false
        
        // Verifica se a Depuração USB (ADB) está ativa
        val isAdbEnabled = intent?.getBooleanExtra("adb", false) ?: false


        val isPtpEnabled = intent?.getBooleanExtra("ptp", false) ?: false

        return isUsbConnected && (isMtpEnabled || isAdbEnabled || isPtpEnabled)
    }


    private fun openDeveloperSettings() {
        val intent = Intent(android.provider.Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS)
        // Garante que a nova tela seja aberta corretamente
        intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK 
        startActivity(intent)
    }

    private fun isDeveloperModeEnabled(): Boolean {
        // Usamos o ContentResolver para ler uma configuração do sistema.
        // O valor 1 indica ativado (ENABLED); 0 ou NotFound indica desativado.
        return android.provider.Settings.Secure.getInt(
            contentResolver, 
            android.provider.Settings.Global.DEVELOPMENT_SETTINGS_ENABLED, 
            0 // Valor padrão: 0 (desativado)
        ) == 1
    }
}