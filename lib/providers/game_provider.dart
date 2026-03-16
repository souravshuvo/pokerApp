import 'package:flutter/foundation.dart';
import '../models/game_models.dart';
import '../services/socket_service.dart';
import '../services/table_service.dart';

class GameProvider extends ChangeNotifier {
  List<GameTable> _tables = [];
  GameTable? _currentTable;
  bool _isLoading = false;
  String? _errorMessage;
  String? _myPlayerId;
  int _timeLeft = 30;
  String? _winnerMessage;

  List<GameTable> get tables => _tables;
  GameTable? get currentTable => _currentTable;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get myPlayerId => _myPlayerId;
  int get timeLeft => _timeLeft;
  String? get winnerMessage => _winnerMessage;

  PlayerModel? get myPlayer => _currentTable?.players
      .where((p) => p.id == _myPlayerId)
      .firstOrNull;

  bool get isMyTurn => myPlayer?.isCurrentTurn ?? false;

  void setPlayerId(String id) {
    _myPlayerId = id;
  }

  Future<void> fetchTables() async {
    _isLoading = true;
    notifyListeners();
    _tables = await TableService.getTables();
    _isLoading = false;
    notifyListeners();
  }

  void joinTable(String tableId, int buyInAmount) {
    _winnerMessage = null;
    SocketService.instance.joinTable(tableId, buyInAmount);
    _setupSocketListeners(tableId);
  }

  void leaveTable() {
    if (_currentTable != null) {
      SocketService.instance.leaveTable(_currentTable!.id);
      _currentTable = null;
      notifyListeners();
    }
  }

  void _setupSocketListeners(String tableId) {
    final socket = SocketService.instance;

    socket.on('game_state', (data) {
      _currentTable = GameTable.fromJson(data);
      notifyListeners();
    });

    socket.on('timer_update', (data) {
      _timeLeft = data['timeLeft'] ?? 30;
      notifyListeners();
    });

    socket.on('game_end', (data) {
      _winnerMessage = data['message'] ?? 'Round ended';
      notifyListeners();
    });

    socket.on('game_error', (data) {
      _errorMessage = data['message'] ?? 'Game error';
      notifyListeners();
    });
  }

  void fold() {
    if (_currentTable != null) SocketService.instance.fold(_currentTable!.id);
  }

  void check() {
    if (_currentTable != null) SocketService.instance.check(_currentTable!.id);
  }

  void call() {
    if (_currentTable != null) SocketService.instance.call(_currentTable!.id);
  }

  void raise(int amount) {
    if (_currentTable != null) SocketService.instance.raise(_currentTable!.id, amount);
  }

  void allIn() {
    if (_currentTable != null) SocketService.instance.allIn(_currentTable!.id);
  }

  void clearWinnerMessage() {
    _winnerMessage = null;
    notifyListeners();
  }
}
