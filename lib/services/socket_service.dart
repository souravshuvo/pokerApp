import 'package:socket_io_client/socket_io_client.dart' as io;
import '../utils/constants.dart';

class SocketService {
  static SocketService? _instance;
  late io.Socket _socket;
  bool _isConnected = false;

  static SocketService get instance {
    _instance ??= SocketService._internal();
    return _instance!;
  }

  SocketService._internal();

  bool get isConnected => _isConnected;

  void connect(String token) {
    _socket = io.io(
      AppConstants.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .enableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(5)
          .build(),
    );

    _socket.onConnect((_) {
      _isConnected = true;
      print('Socket connected');
    });

    _socket.onDisconnect((_) {
      _isConnected = false;
      print('Socket disconnected');
    });

    _socket.onConnectError((err) {
      print('Socket connect error: $err');
    });
  }

  void disconnect() {
    _socket.disconnect();
    _isConnected = false;
  }

  // Emit events
  void joinTable(String tableId, int buyInAmount) {
    _socket.emit('join_table', {'tableId': tableId, 'buyInAmount': buyInAmount});
  }

  void leaveTable(String tableId) {
    _socket.emit('leave_table', {'tableId': tableId});
  }

  void fold(String tableId) {
    _socket.emit('player_action', {'tableId': tableId, 'action': 'fold'});
  }

  void check(String tableId) {
    _socket.emit('player_action', {'tableId': tableId, 'action': 'check'});
  }

  void call(String tableId) {
    _socket.emit('player_action', {'tableId': tableId, 'action': 'call'});
  }

  void raise(String tableId, int amount) {
    _socket.emit('player_action', {
      'tableId': tableId,
      'action': 'raise',
      'amount': amount,
    });
  }

  void allIn(String tableId) {
    _socket.emit('player_action', {'tableId': tableId, 'action': 'all_in'});
  }

  // Listen to events
  void on(String event, Function(dynamic) handler) {
    _socket.on(event, handler);
  }

  void off(String event) {
    _socket.off(event);
  }

  void onGameState(Function(dynamic) handler) => on('game_state', handler);
  void onPlayerJoined(Function(dynamic) handler) => on('player_joined', handler);
  void onPlayerLeft(Function(dynamic) handler) => on('player_left', handler);
  void onGameStart(Function(dynamic) handler) => on('game_start', handler);
  void onNewRound(Function(dynamic) handler) => on('new_round', handler);
  void onPlayerAction(Function(dynamic) handler) => on('player_action_result', handler);
  void onTimerUpdate(Function(dynamic) handler) => on('timer_update', handler);
  void onGameEnd(Function(dynamic) handler) => on('game_end', handler);
  void onError(Function(dynamic) handler) => on('game_error', handler);
  void onChipsUpdate(Function(dynamic) handler) => on('chips_update', handler);
}
