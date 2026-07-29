import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter/foundation.dart';
import 'api_config.dart';

class SocketService {
  static IO.Socket? _socket;
  static String get serverUrl => ApiConfig.baseUrl;

  static IO.Socket get socket {
    if (_socket == null) init();
    return _socket!;
  }

  static void init() {
    if (_socket != null) return;
    
    _socket = IO.io(serverUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });

    _socket!.onConnect((_) {
      debugPrint('Socket.IO Connected');
    });

    _socket!.onDisconnect((_) {
      debugPrint('Socket.IO Disconnected');
    });
  }

  static void trackJourney(String journeyId, Function(dynamic) onUpdate, {Function(dynamic)? onStarted}) {
    if (_socket == null) init();

    _socket!.emit('track_journey', journeyId);

    // Backend sends tracking_started as immediate confirmation
    _socket!.on('tracking_started', (data) {
      debugPrint('Tracking confirmed for journey: ${data['journeyId']}');
      onStarted?.call(data);
    });
    
    _socket!.on('journey_update', (data) {
      if (data['journeyId'] == journeyId) {
        onUpdate(data);
      }
    });
  }

  static void stopTracking() {
    if (_socket != null) {
      _socket!.off('journey_update');
      _socket!.off('tracking_started');
    }
  }
}
