import 'package:flutter/material.dart';
import '../../mechanic/models/service_request_model.dart';
import '../../mechanic/services/mechanic_service.dart';

class HistoryProvider extends ChangeNotifier {
  final MechanicService _service = MechanicService();

  List<ServiceRequestModel> _history = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ServiceRequestModel> get history => _history;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<ServiceRequestModel> get completedHistory =>
      _history.where((h) => h.isDone).toList();

  List<ServiceRequestModel> get activeHistory =>
      _history.where((h) => h.isActive).toList();

  Future<void> loadHistory(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _history = await _service.getHistory(userId);
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> refresh(String userId) => loadHistory(userId);
}
