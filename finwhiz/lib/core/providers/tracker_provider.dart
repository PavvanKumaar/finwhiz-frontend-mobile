import 'package:flutter/material.dart';

import '../../features/tracker/data/emergency_fund_api.dart';
import '../../features/tracker/data/fd_api.dart';
import '../../features/tracker/data/loan_api.dart';
import '../../features/tracker/data/stock_api.dart';
import '../models/tracker_models.dart';

class TrackerProvider extends ChangeNotifier {
  TrackerProvider({
    LoanApi? loanApi,
    EmergencyFundApi? emergencyFundApi,
    StockApi? stockApi,
    FdApi? fdApi,
  })  : _loanApi = loanApi ?? LoanApi(),
        _emergencyFundApi = emergencyFundApi ?? EmergencyFundApi(),
        _stockApi = stockApi ?? StockApi(),
        _fdApi = fdApi ?? FdApi();

  final LoanApi _loanApi;
  final EmergencyFundApi _emergencyFundApi;
  final StockApi _stockApi;
  final FdApi _fdApi;

  bool _isLoading = false;
  String? _errorMessage;
  int? _defaultPortfolioId;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ── Loans ──────────────────────────────────────────────────────────────────
  List<LoanModel> _loans = [];

  List<LoanModel> get loans => List.unmodifiable(_loans);

  double get totalOutstanding => _loans.fold(0.0, (s, l) => s + l.remainingBalance);

  double get totalMonthlyEmi =>
      _loans.where((l) => !l.isPaid).fold(0.0, (s, l) => s + l.emiAmount);

  Future<void> addLoan({
    required String loanName,
    required double principalAmount,
    required double interestRate,
    required int tenureMonths,
    required double emiAmount,
    required DateTime startDate,
  }) async {
    final endDate = DateTime(startDate.year, startDate.month + tenureMonths, startDate.day);
    final loan = await _loanApi.createLoan(
      loanName: loanName,
      principalAmount: principalAmount,
      interestRate: interestRate,
      tenureMonths: tenureMonths,
      emiAmount: emiAmount,
      startDate: startDate,
      endDate: endDate,
    );
    _loans = [..._loans, loan];
    notifyListeners();
  }

  Future<void> payLoan(String loanId, double amountPaid) async {
    await _loanApi.payLoan(loanId: int.parse(loanId), amountPaid: amountPaid);
    await _loadLoans();
    notifyListeners();
  }

  // ── Emergency Fund ─────────────────────────────────────────────────────────
  EmergencyFundModel _emergencyFund = EmergencyFundModel.empty;

  EmergencyFundModel get emergencyFund => _emergencyFund;

  Future<void> addEmergencyContribution(double amount, String source) async {
    await _emergencyFundApi.addContribution(amount: amount, notes: source);
    await _loadEmergencyFund();
    notifyListeners();
  }

  // ── Assets (stock + FD from the backend; crypto/property/bonds local-only,
  //    since the backend has no matching endpoints for those types) ─────────
  List<AssetModel> _remoteAssets = [];
  final List<AssetModel> _localAssets = [];

  List<AssetModel> get assets => List.unmodifiable([..._remoteAssets, ..._localAssets]);

  double get totalPortfolio => assets.fold(0.0, (s, a) => s + a.currentValue);

  /// Crypto/property/bonds have no backend model — kept in memory only for
  /// this session.
  void addLocalAsset(AssetModel asset) {
    _localAssets.add(asset);
    notifyListeners();
  }

  Future<void> addStockAsset({
    required String symbol,
    required String name,
    required double quantity,
    required double buyPrice,
    String? sector,
  }) async {
    _defaultPortfolioId ??= await _stockApi.ensureDefaultPortfolio();
    await _stockApi.buy(
      portfolioId: _defaultPortfolioId!,
      stockSymbol: symbol,
      stockName: name,
      quantity: quantity,
      buyPrice: buyPrice,
      sector: sector,
    );
    await _loadStocks();
    notifyListeners();
  }

  Future<void> sellStock({
    required int holdingId,
    required double quantity,
    required double sellPrice,
  }) async {
    await _stockApi.sell(holdingId: holdingId, quantity: quantity, sellPrice: sellPrice);
    await _loadStocks();
    notifyListeners();
  }

  Future<void> addFdAsset({
    required String bankName,
    required double principalAmount,
    required double interestRate,
    required int tenureMonths,
    required DateTime maturityDate,
    required double maturityAmount,
  }) async {
    await _fdApi.createFd(
      bankName: bankName,
      principalAmount: principalAmount,
      interestRate: interestRate,
      tenureMonths: tenureMonths,
      startDate: DateTime.now(),
      maturityDate: maturityDate,
      maturityAmount: maturityAmount,
    );
    await _loadFds();
    notifyListeners();
  }

  // Weekly chart data (Mon→Sun relative values 0-1) — decorative, no
  // backend time-series endpoint backs this.
  final List<double> weeklyData = [0.42, 0.60, 0.50, 0.78, 1.00, 0.68, 0.44];

  // ── Load ───────────────────────────────────────────────────────────────────
  Future<void> loadAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await Future.wait([
        _loadLoans(),
        _loadEmergencyFund(),
        _loadStocks(),
        _loadFds(),
      ]);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadLoans() async {
    _loans = await _loanApi.getLoans();
  }

  Future<void> _loadEmergencyFund() async {
    final fund = await _emergencyFundApi.getFund();
    if (fund != null) {
      _emergencyFund = fund;
      return;
    }
    // No fund yet — seed a starter goal so contributions have somewhere to
    // go, since the app has no separate "set up your goal" screen.
    _emergencyFund = await _emergencyFundApi.createFund(
      targetAmount: 10000,
      monthlyExpense: 2000,
    );
  }

  Future<void> _loadStocks() async {
    final stocks = await _stockApi.getHoldingsPerformance();
    _remoteAssets = [
      ..._remoteAssets.where((a) => a.type != AssetType.stock),
      ...stocks,
    ];
  }

  Future<void> _loadFds() async {
    final fds = await _fdApi.getFds();
    _remoteAssets = [
      ..._remoteAssets.where((a) => a.type != AssetType.fixedDeposit),
      ...fds,
    ];
  }
}
