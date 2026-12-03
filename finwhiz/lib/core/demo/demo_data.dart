// lib/core/demo/demo_data.dart
//
// Placeholder data so the app can run with no backend at all.
//
// Everything here is shaped exactly like the real backend's JSON responses,
// so it flows through the normal `*Api` classes and model `fromJson`
// factories untouched. It is used in two ways (see
// `lib/core/network/placeholder_interceptors.dart`):
//
//   1. Demo account — signing in with [DemoData.email] / [DemoData.password]
//      (or the legacy admin@email.com / admin123), or running with
//      `--dart-define=DEMO_MODE=true`, serves *every* request from
//      [DemoBackend] without touching the network. Writes (new
//      transactions, loan payments, contributions, ...) are kept in memory
//      for the rest of the app session.
//
//   2. Fallback — for a real account, a GET that fails because the backend
//      is unreachable (offline, timeout, 5xx) is answered with the matching
//      placeholder payload instead of an error.

import 'dart:math' as math;

class DemoData {
  DemoData._();

  // ── Demo account ──────────────────────────────────────────────────────────
  static const String email = 'demo@finwhiz.app';
  static const String password = 'Demo@1234';

  /// Kept so the credentials the team already used keep working.
  static const String legacyAdminEmail = 'admin@email.com';
  static const String legacyAdminPassword = 'admin123';

  static const String accessToken = 'finwhiz-demo-access-token';
  static const String refreshToken = 'finwhiz-demo-refresh-token';

  static bool isDemoCredentials(Object? email, Object? password) {
    final e = email?.toString().trim().toLowerCase();
    return (e == DemoData.email && password == DemoData.password) ||
        (e == legacyAdminEmail && password == legacyAdminPassword);
  }

  static Map<String, dynamic> user() => {
        'id': 1001,
        'email': email,
        'full_name': 'Alex Morgan',
        'avatar_url': null,
        'totp_enabled': false,
        'security_questions_set': true,
      };

  static Map<String, dynamic> tokens() => {
        'access_token': accessToken,
        'refresh_token': refreshToken,
        'token_type': 'bearer',
      };

  static Map<String, dynamic> session() => {
        'expiry': DateTime.now().add(const Duration(days: 7)).toIso8601String(),
        'scopes': ['read', 'write'],
        'device': 'Demo device',
      };

  static List<Map<String, dynamic>> sessions() => [
        {
          'id': 'demo-session-1',
          'device_name': 'This device',
          'platform': 'mobile',
          'last_seen': DateTime.now().toIso8601String(),
          'location': 'San Francisco, US',
          'is_current': true,
        },
        {
          'id': 'demo-session-2',
          'device_name': 'Chrome on MacBook',
          'platform': 'web',
          'last_seen': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
          'location': 'San Francisco, US',
          'is_current': false,
        },
      ];

  static const List<String> categories = [
    'Food & Dining',
    'Groceries',
    'Entertainment',
    'Shopping',
    'Income',
    'Transportation',
    'Travel',
    'Utilities',
    'Rent',
    'Healthcare',
    'Education',
    'Subscriptions',
    'Investments',
    'Salary',
    'Transfer',
  ];

  static Map<String, dynamic> securityQuestionCatalog() => {
        'questions': [
          {'question_id': 'first_pet', 'prompt': 'What was the name of your first pet?'},
          {'question_id': 'birth_city', 'prompt': 'In which city were you born?'},
          {'question_id': 'first_school', 'prompt': 'What was the name of your first school?'},
          {'question_id': 'mother_maiden', 'prompt': "What is your mother's maiden name?"},
          {'question_id': 'favorite_teacher', 'prompt': 'Who was your favourite teacher?'},
        ],
      };

  static String _day(DateTime d) => d.toIso8601String().split('T').first;
  static DateTime _ago(int days, [int hour = 12]) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour).subtract(Duration(days: days));
  }

  static Map<String, dynamic> _tx(
    int id,
    int daysAgo,
    String paidTo,
    double amount,
    String category, {
    String debitCredit = 'debit',
    String? notes,
    int hour = 12,
  }) =>
      {
        'id': id,
        'amount': amount,
        'paid_to': paidTo,
        'event_name': null,
        'notes': notes,
        'debit_credit': debitCredit,
        'people': null,
        'who_owes_how_much': null,
        'i_owe_how_much': null,
        'category': category,
        'date': _ago(daysAgo, hour).toIso8601String(),
        'is_multiple_items': false,
        'items': <Map<String, dynamic>>[],
      };

  /// About six weeks of realistic activity, newest first.
  static List<Map<String, dynamic>> transactions() => [
        _tx(1, 0, 'Blue Bottle Coffee', 6.75, 'Food & Dining', hour: 9),
        _tx(2, 0, 'Uber', 18.40, 'Transportation', hour: 8),
        _tx(3, 1, 'Whole Foods Market', 92.36, 'Groceries'),
        _tx(4, 1, 'Netflix', 15.49, 'Subscriptions', notes: 'Monthly plan'),
        _tx(5, 2, 'Chipotle', 13.20, 'Food & Dining', hour: 13),
        _tx(6, 3, 'Shell', 48.10, 'Transportation'),
        _tx(7, 3, 'AMC Theatres', 32.00, 'Entertainment', hour: 20),
        _tx(8, 4, 'Amazon', 64.99, 'Shopping', notes: 'Headphones'),
        _tx(9, 5, 'Trader Joe\'s', 57.82, 'Groceries'),
        _tx(10, 6, 'PG&E', 112.45, 'Utilities', notes: 'Electricity bill'),
        _tx(11, 7, 'Acme Corp', 4200.00, 'Salary', debitCredit: 'credit', notes: 'Monthly salary'),
        _tx(12, 7, 'Greenview Apartments', 1650.00, 'Rent'),
        _tx(13, 8, 'Spotify', 10.99, 'Subscriptions'),
        _tx(14, 9, 'CVS Pharmacy', 23.60, 'Healthcare'),
        _tx(15, 10, 'Sweetgreen', 15.75, 'Food & Dining', hour: 13),
        _tx(16, 11, 'Vanguard', 500.00, 'Investments', notes: 'Index fund SIP'),
        _tx(17, 12, 'Target', 78.30, 'Shopping'),
        _tx(18, 13, 'Comcast', 69.99, 'Utilities', notes: 'Internet'),
        _tx(19, 14, 'Udemy', 19.99, 'Education', notes: 'Flutter course'),
        _tx(20, 15, 'Safeway', 84.12, 'Groceries'),
        _tx(21, 16, 'Upwork client', 650.00, 'Income', debitCredit: 'credit', notes: 'Freelance project'),
        _tx(22, 18, 'Delta Airlines', 289.00, 'Travel', notes: 'Weekend trip'),
        _tx(23, 19, 'Airbnb', 210.00, 'Travel'),
        _tx(24, 21, 'Lyft', 22.75, 'Transportation'),
        _tx(25, 23, 'Costco', 143.55, 'Groceries'),
        _tx(26, 25, 'Steam', 29.99, 'Entertainment'),
        _tx(27, 28, 'Venmo — Sam', 40.00, 'Transfer', notes: 'Dinner split'),
        _tx(28, 30, 'Ramen Nagi', 27.40, 'Food & Dining', hour: 19),
        _tx(29, 32, 'PG&E', 98.20, 'Utilities'),
        _tx(30, 37, 'Acme Corp', 4200.00, 'Salary', debitCredit: 'credit', notes: 'Monthly salary'),
        _tx(31, 37, 'Greenview Apartments', 1650.00, 'Rent'),
        _tx(32, 40, 'Whole Foods Market', 101.08, 'Groceries'),
      ];

  static List<Map<String, dynamic>> loans() {
    final now = DateTime.now();
    return [
      {
        'id': 1,
        'loan_name': 'Car Loan',
        'principal_amount': 24000.0,
        'interest_rate': 6.9,
        'tenure_months': 48,
        'emi_amount': 573.0,
        'start_date': _day(DateTime(now.year - 1, now.month, 5)),
        'end_date': _day(DateTime(now.year + 3, now.month, 5)),
        'remaining_balance': 17800.0,
        'status': 'active',
      },
      {
        'id': 2,
        'loan_name': 'Student Loan',
        'principal_amount': 32000.0,
        'interest_rate': 4.5,
        'tenure_months': 120,
        'emi_amount': 332.0,
        'start_date': _day(DateTime(now.year - 3, now.month, 15)),
        'end_date': _day(DateTime(now.year + 7, now.month, 15)),
        'remaining_balance': 24150.0,
        'status': 'active',
      },
    ];
  }

  static Map<String, dynamic> emergencyFund() => {
        'id': 1,
        'target_amount': 15000.0,
        'current_amount': 9250.0,
        'monthly_expense': 2500.0,
      };

  static List<Map<String, dynamic>> contributions() => [
        {'id': 1, 'amount': 750.0, 'contribution_date': _day(_ago(6)), 'notes': 'Salary auto-save'},
        {'id': 2, 'amount': 300.0, 'contribution_date': _day(_ago(16)), 'notes': 'Freelance bonus'},
        {'id': 3, 'amount': 750.0, 'contribution_date': _day(_ago(36)), 'notes': 'Salary auto-save'},
        {'id': 4, 'amount': 1200.0, 'contribution_date': _day(_ago(66)), 'notes': 'Tax refund'},
        {'id': 5, 'amount': 6250.0, 'contribution_date': _day(_ago(120)), 'notes': 'Opening balance'},
      ];

  static List<Map<String, dynamic>> stockHoldings() => [
        _holding(1, 'AAPL', 'Apple Inc.', 15, 172.40, 189.95, 'Technology'),
        _holding(2, 'MSFT', 'Microsoft Corp.', 8, 331.10, 415.20, 'Technology'),
        _holding(3, 'VOO', 'Vanguard S&P 500 ETF', 6, 402.00, 468.30, 'ETF'),
        _holding(4, 'NKE', 'Nike Inc.', 10, 104.80, 93.15, 'Consumer'),
      ];

  static Map<String, dynamic> _holding(
    int id,
    String symbol,
    String name,
    double qty,
    double avg,
    double price,
    String sector,
  ) {
    final invested = qty * avg;
    final value = qty * price;
    return {
      'holding_id': id,
      'symbol': symbol,
      'stock_name': name,
      'sector': sector,
      'quantity': qty,
      'avg_buy_price': avg,
      'current_price': price,
      'invested_value': invested,
      'current_value': value,
      'gain_loss': value - invested,
      'gain_loss_pct': invested > 0 ? (value - invested) / invested * 100 : 0.0,
    };
  }

  static List<Map<String, dynamic>> fds() {
    final now = DateTime.now();
    return [
      {
        'id': 1,
        'bank_name': 'Chase',
        'principal_amount': 5000.0,
        'interest_rate': 4.75,
        'tenure_months': 12,
        'start_date': _day(DateTime(now.year, now.month - 4, 1)),
        'maturity_date': _day(DateTime(now.year, now.month + 8, 1)),
        'maturity_amount': 5237.5,
      },
      {
        'id': 2,
        'bank_name': 'Ally Bank',
        'principal_amount': 10000.0,
        'interest_rate': 4.25,
        'tenure_months': 24,
        'start_date': _day(DateTime(now.year - 1, now.month, 10)),
        'maturity_date': _day(DateTime(now.year + 1, now.month, 10)),
        'maturity_amount': 10868.0,
      },
    ];
  }

  static Map<String, dynamic> latestAnalysis() => {
        'summary': {
          'llm_insights':
              'Dining out and coffee runs make up about 18% of your monthly '
                  'spending — trimming two takeout meals a week would free up '
                  'roughly \$120/month. Groceries are steady, and you are on '
                  'track to reach your emergency-fund goal in about 8 months.',
        },
      };

  static String chatReply(String query) {
    final q = query.toLowerCase();
    if (q.contains('spend') || q.contains('spent')) {
      return 'In the last 30 days you spent about \$3,050, mostly on rent '
          '(\$1,650), groceries (\$234) and transportation (\$89). '
          '(Sample data — the assistant is running in offline demo mode.)';
    }
    if (q.contains('save') || q.contains('saving') || q.contains('budget')) {
      return 'You save roughly 27% of your income. Moving the \$120/month '
          'you spend on takeout into your emergency fund would get you to '
          'your goal about two months sooner. (Sample data — offline demo mode.)';
    }
    return "I'm running in offline demo mode, so I can only answer from "
        'sample data. Try asking "How much did I spend this month?" or '
        '"How can I save more?".';
  }
}

/// In-memory stand-in for the backend. [handle] returns the response body
/// for a request, `null` if the path is unknown. A [DemoResponse] with a
/// non-2xx status is returned for request errors (e.g. selling too many
/// shares).
class DemoBackend {
  DemoBackend._() {
    reset();
  }

  static final DemoBackend instance = DemoBackend._();

  late List<Map<String, dynamic>> _transactions;
  late List<Map<String, dynamic>> _loans;
  late Map<String, dynamic>? _fund;
  late List<Map<String, dynamic>> _contributions;
  late List<Map<String, dynamic>> _holdings;
  late List<Map<String, dynamic>> _portfolios;
  late List<Map<String, dynamic>> _fds;
  late Map<String, dynamic> _user;

  /// Restores every collection to the seed data.
  void reset() {
    _transactions = DemoData.transactions();
    _loans = DemoData.loans();
    _fund = DemoData.emergencyFund();
    _contributions = DemoData.contributions();
    _holdings = DemoData.stockHoldings();
    _portfolios = [
      {'id': 1, 'portfolio_name': 'My Portfolio'}
    ];
    _fds = DemoData.fds();
    _user = DemoData.user();
  }

  int _nextId(List<Map<String, dynamic>> list) =>
      list.fold<int>(0, (m, e) => math.max(m, (e['id'] ?? e['holding_id'] ?? 0) as int)) + 1;

  static Map<String, dynamic> _map(Object? data) =>
      data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};

  static double _num(Object? v, [double fallback = 0]) =>
      v is num ? v.toDouble() : double.tryParse('$v') ?? fallback;

  /// Read-only placeholder payload for a GET, used as a fallback when the
  /// real backend can't be reached. Never mutates state.
  Object? placeholderFor(String path) => _get(_normalize(path));

  DemoResponse? handle(String method, String rawPath, Object? data) {
    final path = _normalize(rawPath);
    final m = method.toUpperCase();
    if (m == 'GET') {
      final body = _get(path);
      return body == null ? null : DemoResponse(200, body);
    }
    return _write(m, path, _map(data));
  }

  /// Strips scheme/host and query string so both relative and absolute
  /// request paths match.
  static String _normalize(String path) {
    var p = path;
    final uri = Uri.tryParse(p);
    if (uri != null && uri.hasScheme) p = uri.path;
    final q = p.indexOf('?');
    if (q >= 0) p = p.substring(0, q);
    if (p.length > 1 && p.endsWith('/')) p = p.substring(0, p.length - 1);
    return p;
  }

  Object? _get(String path) {
    switch (path) {
      case '/auth/me':
        return Map<String, dynamic>.from(_user);
      case '/auth/session':
        return DemoData.session();
      case '/auth/sessions':
        return DemoData.sessions();
      case '/auth/security-questions/catalog':
      case '/auth/forgot-password/security-questions':
        return DemoData.securityQuestionCatalog();
      case '/transactions':
        final list = [..._transactions]
          ..sort((a, b) => (b['date'] as String).compareTo(a['date'] as String));
        return list;
      case '/transactions/categories':
        return {'categories': DemoData.categories};
      case '/loan':
        return _loans.map((e) => Map<String, dynamic>.from(e)).toList();
      case '/emergency-fund':
        // Real backend 404s when there's no fund; callers handle that.
        return _fund == null ? null : {'fund': Map<String, dynamic>.from(_fund!)};
      case '/emergency-fund/contributions':
        return _contributions.map((e) => Map<String, dynamic>.from(e)).toList();
      case '/stock/performance':
        final holdings = _holdings.map((e) => Map<String, dynamic>.from(e)).toList();
        final invested = holdings.fold<double>(0, (s, h) => s + _num(h['invested_value']));
        final value = holdings.fold<double>(0, (s, h) => s + _num(h['current_value']));
        return {
          'holdings': holdings,
          'total_invested': invested,
          'total_current_value': value,
          'total_gain_loss': value - invested,
        };
      case '/stock/portfolio':
        return _portfolios.map((e) => Map<String, dynamic>.from(e)).toList();
      case '/fd':
        return _fds.map((e) => Map<String, dynamic>.from(e)).toList();
      case '/api/latest-analysis':
        return DemoData.latestAnalysis();
    }
    return null;
  }

  DemoResponse? _write(String method, String path, Map<String, dynamic> body) {
    final today = DateTime.now().toIso8601String().split('T').first;

    // ── Auth ──────────────────────────────────────────────────────────────
    switch (path) {
      case '/auth/login':
      case '/auth/google':
      case '/auth/2fa/verify-login':
      case '/auth/register/complete':
      case '/auth/refresh':
        return DemoResponse(200, DemoData.tokens());
      case '/auth/register':
      case '/auth/resend-otp':
      case '/auth/forgot-password':
      case '/auth/forgot-password/resend-otp':
      case '/auth/forgot-password/verify-security-answers':
      case '/auth/forgot-password/reset':
      case '/auth/security-questions':
      case '/auth/logout-all':
        return const DemoResponse(200, {'detail': 'ok'});
      case '/auth/verify-otp':
        return const DemoResponse(200, {'registration_token': 'demo-registration-token'});
      case '/auth/forgot-password/verify-otp':
        return const DemoResponse(200, {'reset_token': 'demo-reset-token', 'verified': true});
      case '/auth/me':
        if (method == 'PUT') {
          if (body['full_name'] != null) _user['full_name'] = body['full_name'];
          if (body['email'] != null) _user['email'] = body['email'];
        }
        return DemoResponse(200, Map<String, dynamic>.from(_user));
      case '/auth/me/avatar':
        return DemoResponse(200, Map<String, dynamic>.from(_user));
      case '/auth/2fa/setup':
        return const DemoResponse(200, {
          'secret': 'JBSWY3DPEHPK3PXP',
          'otpauth_url': 'otpauth://totp/FinWhiz:demo@finwhiz.app?secret=JBSWY3DPEHPK3PXP&issuer=FinWhiz',
        });
      case '/auth/2fa/confirm':
        _user['totp_enabled'] = true;
        return const DemoResponse(200, {'totp_enabled': true});
      case '/auth/2fa/disable':
        _user['totp_enabled'] = false;
        return const DemoResponse(200, {'totp_enabled': false});
    }
    if (path.startsWith('/auth/sessions/')) {
      return const DemoResponse(200, {'detail': 'ok'});
    }

    // ── Transactions ──────────────────────────────────────────────────────
    if (path == '/transactions/create') {
      final tx = {
        ...body,
        'id': _nextId(_transactions),
        'items': body['items'] ?? <Map<String, dynamic>>[],
        'is_multiple_items': body['is_multiple_items'] ?? false,
      };
      _transactions.insert(0, tx);
      return DemoResponse(200, Map<String, dynamic>.from(tx));
    }
    if (path == '/transactions/extract') {
      return DemoResponse(200, _extract(body['text']?.toString() ?? ''));
    }

    // ── Loans ─────────────────────────────────────────────────────────────
    if (path == '/loan') {
      final loan = {
        ...body,
        'id': _nextId(_loans),
        'remaining_balance': body['principal_amount'],
        'status': 'active',
      };
      _loans.add(loan);
      return DemoResponse(200, Map<String, dynamic>.from(loan));
    }
    final payment = RegExp(r'^/loan/(\d+)/payment$').firstMatch(path);
    if (payment != null) {
      final id = int.parse(payment.group(1)!);
      final loan = _loans.where((l) => l['id'] == id).firstOrNull;
      if (loan == null) return const DemoResponse(404, {'detail': 'Loan not found'});
      final remaining = math.max(0.0, _num(loan['remaining_balance']) - _num(body['amount_paid']));
      loan['remaining_balance'] = remaining;
      if (remaining == 0) loan['status'] = 'closed';
      return DemoResponse(200, {'remaining_balance': remaining});
    }

    // ── Emergency fund ────────────────────────────────────────────────────
    if (path == '/emergency-fund') {
      _fund = {
        'id': 1,
        'target_amount': _num(body['target_amount'], 10000),
        'current_amount': _fund == null ? 0.0 : _num(_fund!['current_amount']),
        'monthly_expense': _num(body['monthly_expense'], 2000),
      };
      return DemoResponse(200, Map<String, dynamic>.from(_fund!));
    }
    if (path == '/emergency-fund/contribution') {
      final amount = _num(body['amount']);
      final c = {
        'id': _nextId(_contributions),
        'amount': amount,
        'contribution_date': body['contribution_date'] ?? today,
        'notes': body['notes'],
      };
      _contributions.insert(0, c);
      if (_fund == null) {
        _fund = DemoData.emergencyFund();
        _fund!['current_amount'] = 0.0;
      }
      _fund!['current_amount'] = _num(_fund!['current_amount']) + amount;
      return DemoResponse(200, Map<String, dynamic>.from(c));
    }

    // ── Fixed deposits ────────────────────────────────────────────────────
    if (path == '/fd') {
      final fd = {...body, 'id': _nextId(_fds)};
      _fds.add(fd);
      return DemoResponse(200, Map<String, dynamic>.from(fd));
    }

    // ── Stocks ────────────────────────────────────────────────────────────
    if (path == '/stock/portfolio') {
      final p = {'id': _nextId(_portfolios), 'portfolio_name': body['portfolio_name'] ?? 'My Portfolio'};
      _portfolios.add(p);
      return DemoResponse(200, p);
    }
    if (path == '/stock/buy') {
      final symbol = (body['stock_symbol'] ?? '').toString().toUpperCase();
      final qty = _num(body['quantity']);
      final price = _num(body['buy_price']);
      final existing = _holdings.where((h) => h['symbol'] == symbol).firstOrNull;
      if (existing != null) {
        final oldQty = _num(existing['quantity']);
        final newQty = oldQty + qty;
        final avg = newQty > 0 ? (oldQty * _num(existing['avg_buy_price']) + qty * price) / newQty : price;
        _replaceHolding(existing, newQty, avg, price);
      } else {
        _holdings.add(DemoData._holding(
          _holdings.fold<int>(0, (m, h) => math.max(m, h['holding_id'] as int)) + 1,
          symbol,
          (body['stock_name'] ?? symbol).toString(),
          qty,
          price,
          price,
          (body['sector'] ?? '').toString(),
        ));
      }
      return const DemoResponse(200, {'detail': 'ok'});
    }
    if (path == '/stock/sell') {
      final id = body['holding_id'];
      final qty = _num(body['quantity']);
      final holding = _holdings.where((h) => h['holding_id'] == id).firstOrNull;
      if (holding == null) return const DemoResponse(200, {'error': 'Holding not found'});
      final owned = _num(holding['quantity']);
      if (qty > owned) return const DemoResponse(200, {'error': 'Not enough shares'});
      _replaceHolding(holding, owned - qty, _num(holding['avg_buy_price']), _num(body['sell_price'], _num(holding['current_price'])));
      return const DemoResponse(200, {'detail': 'ok'});
    }

    // ── AI assistant ──────────────────────────────────────────────────────
    if (path == '/query-v2') {
      return DemoResponse(200, {'response': DemoData.chatReply(body['query']?.toString() ?? '')});
    }

    return null;
  }

  void _replaceHolding(Map<String, dynamic> h, double qty, double avg, double price) {
    final updated = DemoData._holding(
      h['holding_id'] as int,
      h['symbol'] as String,
      h['stock_name'] as String,
      qty,
      avg,
      price,
      (h['sector'] ?? '') as String,
    );
    h
      ..clear()
      ..addAll(updated);
  }

  /// Very small offline stand-in for the backend's LLM-based extractor:
  /// "spent \$20 on lunch at Chipotle" → a draft transaction.
  Map<String, dynamic> _extract(String text) {
    final amount = RegExp(r'(\d+(?:\.\d{1,2})?)').firstMatch(text);
    if (amount == null) return {'is_transaction': false};
    final lower = text.toLowerCase();
    final isCredit = RegExp(r'\b(got|received|earned|salary|paid me)\b').hasMatch(lower);
    final at = RegExp(r"\b(?:at|to|from)\s+([A-Za-z][\w&' ]{1,30})", caseSensitive: false).firstMatch(text);
    String category = isCredit ? 'Income' : 'Shopping';
    const keywords = {
      'Food & Dining': ['lunch', 'dinner', 'breakfast', 'coffee', 'restaurant', 'pizza'],
      'Groceries': ['grocer', 'supermarket'],
      'Transportation': ['uber', 'lyft', 'taxi', 'gas', 'fuel', 'bus', 'train'],
      'Entertainment': ['movie', 'concert', 'game'],
      'Utilities': ['electric', 'water bill', 'internet', 'phone bill'],
      'Rent': ['rent'],
    };
    for (final entry in keywords.entries) {
      if (entry.value.any(lower.contains)) {
        category = entry.key;
        break;
      }
    }
    return {
      'is_transaction': true,
      'amount': double.parse(amount.group(1)!),
      'paid_to': at?.group(1)?.trim() ?? (isCredit ? 'Income' : 'Purchase'),
      'category': category,
      'debit_credit': isCredit ? 'credit' : 'debit',
      'date': DateTime.now().toIso8601String(),
      'notes': text,
    };
  }
}

class DemoResponse {
  const DemoResponse(this.statusCode, this.data);
  final int statusCode;
  final Object? data;
}
