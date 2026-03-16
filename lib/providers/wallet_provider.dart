import 'package:flutter/foundation.dart';
import '../models/game_models.dart';
import '../services/wallet_service.dart';

class WalletProvider extends ChangeNotifier {
  int _chips = 0;
  List<Transaction> _transactions = [];
  List<Map<String, dynamic>> _packages = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  int get chips => _chips;
  List<Transaction> get transactions => _transactions;
  List<Map<String, dynamic>> get packages => _packages;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<void> fetchBalance() async {
    final result = await WalletService.getBalance();
    if (result['success']) {
      _chips = result['chips'];
      notifyListeners();
    }
  }

  Future<void> fetchTransactions() async {
    _isLoading = true;
    notifyListeners();
    _transactions = await WalletService.getTransactions();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchPackages() async {
    _packages = await WalletService.getChipPackages();
    notifyListeners();
  }

  Future<bool> buyChips(String packageId, String paymentMethod) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    final result = await WalletService.buyChips(packageId, paymentMethod);
    _isLoading = false;

    if (result['success']) {
      _chips = result['chips'];
      _successMessage = result['message'];
      notifyListeners();
      return true;
    }
    _errorMessage = result['message'];
    notifyListeners();
    return false;
  }

  void updateChips(int chips) {
    _chips = chips;
    notifyListeners();
  }
}
