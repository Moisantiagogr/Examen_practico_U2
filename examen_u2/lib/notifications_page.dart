import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  String _deviceToken = 'Cargando...';
  String _lastTitle = 'Sin notificaciones';
  String _lastBody = '';
  int _notificationCount = 0;

  @override
  void initState() {
    super.initState();
    _getDeviceToken();
    _setupMessageHandlers();
  }

  Future<void> _getDeviceToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      setState(() {
        _deviceToken = token ?? 'No disponible';
      });
    } catch (e) {
      setState(() {
        _deviceToken = 'Error al obtener token';
      });
    }
  }

  void _setupMessageHandlers() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;
      final title = notification?.title ?? 'Sin título';
      final body = notification?.body ?? 'Sin contenido';

      setState(() {
        _lastTitle = title;
        _lastBody = body;
        _notificationCount++;
      });

      // Mostrar SnackBar
      _showNotificationSnackBar(title, body);

      // Mostrar Dialog
      _showNotificationDialog(title, body);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      final notification = message.notification;
      final title = notification?.title ?? 'Sin título';
      final body = notification?.body ?? 'Sin contenido';

      setState(() {
        _lastTitle = title;
        _lastBody = body;
        _notificationCount++;
      });

      // Mostrar SnackBar
      _showNotificationSnackBar(title, body);
    });
  }

  void _showNotificationSnackBar(String title, String body) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('📬 $title: $body'),
        backgroundColor: const Color.fromARGB(255, 206, 222, 206),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showNotificationDialog(String title, String body) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _copyTokenToClipboard() {
    Clipboard.setData(ClipboardData(text: _deviceToken));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✓ Token copiado'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Notifications'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Token Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tu Token:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SelectableText(
                      _deviceToken,
                      style: const TextStyle(
                        fontSize: 12,
                        fontFamily: 'Courier',
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _copyTokenToClipboard,
                        icon: const Icon(Icons.copy),
                        label: const Text('Copiar Token'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Counter Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.notifications, size: 32),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Notificaciones Recibidas',
                          style: TextStyle(fontSize: 14),
                        ),
                        Text(
                          _notificationCount.toString(),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Last Notification Section
            const Text(
              'Última Notificación',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Título: $_lastTitle',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Contenido: $_lastBody'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Instructions
            const Text(
              'Pasos para enviar una notificación:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStep('1', 'Copia el token de arriba'),
                  _buildStep('2', 'Ve a Firebase Console'),
                  _buildStep('3', 'Selecciona tu proyecto'),
                  _buildStep('4', 'Engage > Messaging'),
                  _buildStep('5', 'Create campaign > Notification'),
                  _buildStep('6', 'Target > Single device'),
                  _buildStep('7', 'Pega el token y envía'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            '$number. ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
