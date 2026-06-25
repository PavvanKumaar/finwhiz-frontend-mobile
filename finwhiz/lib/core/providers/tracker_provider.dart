import 'package:flutter/material.dart';
import '../../core/models/tracker_models.dart';

class TrackerProvider extends ChangeNotifier {
  TrackerProvider() {
    _initDummyData();
  }

  // ── Loans ──────────────────────────────────────────────────────────────────
  late List<LoanModel> _loans;

  List<LoanModel> get loans => List.unmodifiable(_loans);

  double get totalOutstanding =>
      _loans.fold(0.0, (s, l) => s + l.remainingBalance);

  double get totalMonthlyEmi =>
      _loans.where((l) => !l.isPaid).fold(0.0, (s, l) => s + l.emiAmount);

  // ── Emergency Fund ─────────────────────────────────────────────────────────
  late EmergencyFundModel _emergencyFund;

  EmergencyFundModel get emergencyFund => _emergencyFund;

  void addEmergencyContribution(double amount, String source) {
    final updated = List<ContributionModel>.from(_emergencyFund.contributions)
      ..insert(
        0,
        ContributionModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          source: source.isEmpty ? 'Manual Deposit' : source,
          amount: amount,
          date: DateTime.now(),
          icon: Icons.account_balance_wallet,
        ),
      );
    _emergencyFund = EmergencyFundModel(
      totalSaved: _emergencyFund.totalSaved + amount,
      targetAmount: _emergencyFund.targetAmount,
      monthlyExpense: _emergencyFund.monthlyExpense,
      contributions: updated,
    );
    notifyListeners();
  }

  // ── Assets ─────────────────────────────────────────────────────────────────
  late List<AssetModel> _assets;

  List<AssetModel> get assets => List.unmodifiable(_assets);

  double get totalPortfolio =>
      _assets.fold(0.0, (s, a) => s + a.currentValue);

  void addAsset(AssetModel asset) {
    _assets = [..._assets, asset];
    notifyListeners();
  }

  void addLoan(LoanModel loan) {
    _loans = [..._loans, loan];
    notifyListeners();
  }
  // Weekly chart data (Mon→Sun relative values 0-1)
  final List<double> weeklyData = [0.42, 0.60, 0.50, 0.78, 1.00, 0.68, 0.44];

  // ── Init ───────────────────────────────────────────────────────────────────
  void _initDummyData() {
    final now = DateTime.now();

    _loans = [
      LoanModel(
        id: '1',
        name: 'Home Mortgage',
        institution: 'Federal Reserve',
        loanId: '#MTG-012',
        emiAmount: 1250.00,
        remainingBalance: 184000,
        totalLoan: 250000,
        interestRate: 4.2,
        termPaid: 15,
        termTotal: 360,
        nextDueDate: now.add(const Duration(days: 3)),
        isPaid: false,
        icon: Icons.home_outlined,
      ),
      LoanModel(
        id: '2',
        name: 'Vehicle Loan',
        institution: 'AutoCredit Corp',
        loanId: '#VTL-141',
        emiAmount: 450.00,
        remainingBalance: 12200,
        totalLoan: 20000,
        interestRate: 6.5,
        termPaid: 24,
        termTotal: 60,
        nextDueDate: now.subtract(const Duration(days: 1)),
        isPaid: true,
        icon: Icons.directions_car_outlined,
      ),
    ];

    _emergencyFund = EmergencyFundModel(
      totalSaved: 29250,
      targetAmount: 35000,
      monthlyExpense: 2000,
      contributions: [
        ContributionModel(
          id: '1',
          source: 'Salary Auto-Pay',
          amount: 1200,
          date: DateTime(2023, 10, 1),
          icon: Icons.account_balance_outlined,
        ),
        ContributionModel(
          id: '2',
          source: 'Stock Dividend',
          amount: 450,
          date: DateTime(2023, 10, 12),
          icon: Icons.show_chart,
        ),
        ContributionModel(
          id: '3',
          source: 'Manual Deposit',
          amount: 2000,
          date: DateTime(2023, 8, 30),
          icon: Icons.account_balance_wallet_outlined,
        ),
      ],
    );

    _assets = [
      AssetModel(
        id: '1',
        name: 'AAPL Stock',
        type: AssetType.stock,
        currentValue: 45230,
        institution: 'J.P. Morgan',
        changePercent: 3.4,
        ticker: 'AAPL',
        units: 240,
      ),
      AssetModel(
        id: '2',
        name: 'Chase Fixed Deposit',
        type: AssetType.fixedDeposit,
        currentValue: 50000,
        institution: 'Chase Bank',
        changePercent: 5.0,
        maturityDate: DateTime(2025, 12, 1),
      ),
      AssetModel(
        id: '3',
        name: 'Crypto Portfolio',
        type: AssetType.crypto,
        currentValue: 29362,
        institution: 'Coinbase',
        changePercent: -1.2,
        ticker: 'BTC/ETH',
      ),
    ];
  }
}