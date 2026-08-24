import 'package:flutter/material.dart';

void main() {
  runApp(const SVUCApp());
}

// ==================== 1. GLOBAL STATE & MODELS ====================

class DonationRecord {
  final String id;
  final String donorName;
  final double amount;
  final String paymentMode; // 'Cash' or 'UPI'
  final DateTime date;

  DonationRecord({
    required this.id,
    required this.donorName,
    required this.amount,
    required this.paymentMode,
    required this.date,
  });
}

class ExpenseRecord {
  final String id;
  final String category;
  final double amount;
  final String paymentMode; // 'Cash' or 'UPI'
  final DateTime date;

  ExpenseRecord({
    required this.id,
    required this.category,
    required this.amount,
    required this.paymentMode,
    required this.date,
  });
}

class CommitteeMember {
  final String name;
  final String role;
  final String phone;
  final Color cardColor;

  const CommitteeMember({
    required this.name,
    required this.role,
    required this.phone,
    required this.cardColor,
  });
}

class ScheduleItem {
  final String date;
  final String title;
  final String time;

  const ScheduleItem({
    required this.date,
    required this.title,
    required this.time,
  });
}

class InventoryItem {
  final String name;
  final String qty;
  final String status;

  const InventoryItem({
    required this.name,
    required this.qty,
    required this.status,
  });
}

class AppState {
  static final AppState _instance = AppState._internal();
  factory AppState() => _instance;
  AppState._internal();

  double initialCashDonations = 0.0;
  double initialUpiDonations = 20000.0;

  final List<DonationRecord> donations = [];
  final List<ExpenseRecord> expenses = [];

  String currentLanguage = 'en'; // 'en' or 'te'
  VoidCallback? notify;

  double get totalCashCollection =>
      initialCashDonations +
      donations
          .where((d) => d.paymentMode == 'Cash')
          .fold(0.0, (sum, d) => sum + d.amount);

  double get totalUpiCollection =>
      initialUpiDonations +
      donations
          .where((d) => d.paymentMode == 'UPI')
          .fold(0.0, (sum, d) => sum + d.amount);

  double get totalCollection => totalCashCollection + totalUpiCollection;

  double get totalCashExpense => expenses
      .where((e) => e.paymentMode == 'Cash')
      .fold(0.0, (sum, e) => sum + e.amount);

  double get totalUpiExpense => expenses
      .where((e) => e.paymentMode == 'UPI')
      .fold(0.0, (sum, e) => sum + e.amount);

  double get totalExpense => totalCashExpense + totalUpiExpense;

  double get cashBalance => totalCashCollection - totalCashExpense;
  double get upiBalance => totalUpiCollection - totalUpiExpense;
  double get totalBalance => cashBalance + upiBalance;

  void addDonation(String name, double amount, String mode) {
    donations.insert(
      0,
      DonationRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        donorName: name,
        amount: amount,
        paymentMode: mode,
        date: DateTime.now(),
      ),
    );
    notify?.call();
  }

  void addExpense(String category, double amount, String mode) {
    expenses.insert(
      0,
      ExpenseRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        category: category,
        amount: amount,
        paymentMode: mode,
        date: DateTime.now(),
      ),
    );
    notify?.call();
  }
}

// ==================== 2. MAIN APP ROOT ====================

class SVUCApp extends StatelessWidget {
  const SVUCApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SVUC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFDF8F2),
        primaryColor: const Color(0xFFE87A24),
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE87A24),
          primary: const Color(0xFFE87A24),
        ),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

// ==================== 3. MAIN NAVIGATION ====================

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final appState = AppState();

  @override
  void initState() {
    super.initState();
    appState.notify = () {
      if (mounted) setState(() {});
    };
  }

  final List<Widget> _screens = const [
    HomeScreen(),
    AddDonationScreen(),
    AddExpenseScreen(),
    ReportsScreen(),
    CommitteeMembersScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFFE87A24),
        unselectedItemColor: Colors.grey.shade600,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.volunteer_activism_outlined), activeIcon: Icon(Icons.volunteer_activism), label: 'Donations'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'Expenses'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_outlined), activeIcon: Icon(Icons.bar_chart), label: 'Reports'),
          BottomNavigationBarItem(icon: Icon(Icons.groups_outlined), activeIcon: Icon(Icons.groups), label: 'Members'),
        ],
      ),
    );
  }
}

// ==================== 4. HOME SCREEN ====================

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    final isTe = state.currentLanguage == 'te';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDF8F2),
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.black87),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Row(
          children: const [
            Text('SVUC', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
            Icon(Icons.keyboard_arrow_down, color: Colors.black87),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.campaign_outlined, color: Colors.black87),
            tooltip: 'Announcements',
            onPressed: () => _showAnnouncementDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.translate, color: Colors.black87),
            onPressed: () {
              state.currentLanguage = isTe ? 'en' : 'te';
              state.notify?.call();
            },
          ),
        ],
      ),
      drawer: const SVUCDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ganpati Top Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF2E5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTe ? 'గణపతి బప్పా' : 'Ganpati Bappa',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isTe ? 'మోరియా! 🙏' : 'Morya! 🙏',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.orange.shade100,
                    child: const Icon(Icons.temple_hindu, size: 40, color: Color(0xFFE87A24)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Today Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(isTe ? 'నేటి లెక్కలు' : 'Today', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.orange.shade200),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.auto_graph, size: 14, color: Colors.deepOrange),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios, size: 10, color: Colors.deepOrange),
                    ],
                  ),
                )
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMetricBox(
                    isTe ? 'నేటి సేకరణ' : "Today's Collection",
                    '₹${state.totalCollection.toStringAsFixed(0)}',
                    Icons.arrow_downward,
                    Colors.green.shade100,
                    Colors.green.shade700,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricBox(
                    isTe ? 'నేటి ఖర్చు' : "Today's Expense",
                    '₹${state.totalExpense.toStringAsFixed(0)}',
                    Icons.arrow_upward,
                    Colors.red.shade100,
                    Colors.red.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Balances Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(isTe ? 'నిల్వ వివరాలు' : 'Balances', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(
                  '${isTe ? "మొత్తం" : "Total"}: ₹${state.totalBalance.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFE87A24)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildBalanceTile(
              isTe ? 'నగదు నిల్వ (Cash)' : 'Cash Balance',
              '₹${state.cashBalance.toStringAsFixed(0)}',
              Icons.account_balance_wallet,
              Colors.green.shade50,
              Colors.green,
            ),
            const SizedBox(height: 10),
            _buildBalanceTile(
              isTe ? 'ఆన్‌లైన్ నిల్వ (UPI)' : 'UPI Balance',
              '₹${state.upiBalance.toStringAsFixed(0)}',
              Icons.account_balance,
              Colors.purple.shade50,
              Colors.purple,
            ),
            const SizedBox(height: 10),
            _buildBalanceTile(
              isTe ? 'మొత్తం నిల్వ' : 'Total Balance',
              '₹${state.totalBalance.toStringAsFixed(0)}',
              Icons.payments,
              Colors.orange.shade50,
              const Color(0xFFE87A24),
            ),
            const SizedBox(height: 20),

            // Navigation Cards
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildQuickAction(context, Icons.event_note, 'Schedule', () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ScheduleScreen()));
                  }),
                  _buildQuickAction(context, Icons.inventory_2_outlined, 'Puja Items', () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryScreen()));
                  }),
                  _buildQuickAction(context, Icons.photo_library_outlined, 'Gallery', () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const GalleryScreen()));
                  }),
                  _buildQuickAction(context, Icons.admin_panel_settings_outlined, 'Admin', () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminLoginScreen()));
                  }),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Overall Summary
            Text(isTe ? 'మొత్తం సారాంశం' : 'Overall', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMetricBox(
                    isTe ? 'మొత్తం సేకరణ' : 'Total Collection',
                    '₹${state.totalCollection.toStringAsFixed(0)}',
                    Icons.bar_chart,
                    Colors.green.shade100,
                    Colors.green.shade700,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricBox(
                    isTe ? 'మొత్తం ఖర్చు' : 'Total Expense',
                    '₹${state.totalExpense.toStringAsFixed(0)}',
                    Icons.bar_chart,
                    Colors.red.shade100,
                    Colors.red.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  static Widget _buildMetricBox(String title, String amount, IconData icon, Color bgColor, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontSize: 11, color: Colors.grey.shade700, fontWeight: FontWeight.w600)),
              CircleAvatar(radius: 12, backgroundColor: bgColor, child: Icon(icon, size: 14, color: iconColor)),
            ],
          ),
          const SizedBox(height: 12),
          Text(amount, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  static Widget _buildBalanceTile(String title, String amount, IconData icon, Color bgColor, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4)],
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 20, backgroundColor: bgColor, child: Icon(icon, color: iconColor, size: 20)),
          const SizedBox(width: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const Spacer(),
          Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(width: 6),
          const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildQuickAction(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Column(
          children: [
            CircleAvatar(radius: 22, backgroundColor: const Color(0xFFFFF2E5), child: Icon(icon, color: const Color(0xFFE87A24), size: 22)),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  void _showAnnouncementDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ముఖ్య ప్రకటన (Announcement)'),
        content: const Text('గణేష్ ఉత్సవాల అన్నదానం మరియు లడ్డూ వేలంపాట వివరాలు త్వరలో వెల్లడించబడతాయి. యువత అంతా మండపం వద్దకు చేరుకోవాలి.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('సరే (OK)')),
        ],
      ),
    );
  }
}

// ==================== 5. SIDE DRAWER ====================

class SVUCDrawer extends StatelessWidget {
  const SVUCDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState();

    return Drawer(
      backgroundColor: const Color(0xFFFDF8F2),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
        children: [
          const Text('SVUC', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text('GC2026937', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
          const SizedBox(height: 16),
          const Divider(),
          _drawerItem(context, Icons.home_outlined, 'Home', () => Navigator.pop(context)),
          _drawerItem(context, Icons.calendar_month, 'Celebration Schedule', () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ScheduleScreen()));
          }),
          _drawerItem(context, Icons.inventory_2_outlined, 'Puja Inventory', () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryScreen()));
          }),
          _drawerItem(context, Icons.photo_library_outlined, 'Gallery', () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const GalleryScreen()));
          }),
          _drawerItem(context, Icons.contact_phone_outlined, 'Contact us', () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contact: 9347799023')));
          }),
          const SizedBox(height: 10),
          Text('COMMITTEE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade500)),
          const SizedBox(height: 6),
          _drawerItem(context, Icons.qr_code, 'Committee Code', () {}),
          _drawerItem(context, Icons.edit_outlined, 'Edit Committee Name', () {}),
          _drawerItem(context, Icons.card_membership_outlined, 'Subscription', () {}),
          const SizedBox(height: 10),
          Text('LANGUAGE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade500)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: const Color(0xFFF2ECE4), borderRadius: BorderRadius.circular(24)),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      state.currentLanguage = 'en';
                      state.notify?.call();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: state.currentLanguage == 'en' ? const Color(0xFFE87A24) : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'English',
                        style: TextStyle(
                          color: state.currentLanguage == 'en' ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      state.currentLanguage = 'te';
                      state.notify?.call();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: state.currentLanguage == 'te' ? const Color(0xFFE87A24) : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'తెలుగు',
                        style: TextStyle(
                          color: state.currentLanguage == 'te' ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _drawerItem(context, Icons.lock_outline, 'Admin Login', () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminLoginScreen()));
          }),
        ],
      ),
    );
  }

  Widget _drawerItem(BuildContext context, IconData icon, String title, VoidCallback onTap, {Color color = const Color(0xFFE87A24)}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
      onTap: onTap,
    );
  }
}

// ==================== 6. ADD DONATION SCREEN ====================

class AddDonationScreen extends StatefulWidget {
  const AddDonationScreen({super.key});

  @override
  State<AddDonationScreen> createState() => _AddDonationScreenState();
}

class _AddDonationScreenState extends State<AddDonationScreen> {
  String _paymentMode = 'UPI';
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();

  void _submit() {
    final name = _nameController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (name.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('దయచేసి పేరు మరియు సరైన మొత్తం నమోదు చేయండి.')));
      return;
    }
    AppState().addDonation(name, amount, _paymentMode);
    _nameController.clear();
    _amountController.clear();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Donation Added Successfully!')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Donation', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFFDF8F2),
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person, color: Color(0xFFE87A24)),
                      hintText: 'Donor Name (భక్తుని పేరు)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.currency_rupee, color: Color(0xFFE87A24)),
                      hintText: 'Amount (మొత్తం)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  RadioListTile<String>(
                    value: 'Cash',
                    groupValue: _paymentMode,
                    activeColor: const Color(0xFFE87A24),
                    secondary: CircleAvatar(backgroundColor: Colors.green.shade50, child: const Icon(Icons.payments, color: Colors.green)),
                    title: const Text('Cash', style: TextStyle(fontWeight: FontWeight.bold)),
                    onChanged: (val) => setState(() => _paymentMode = val!),
                  ),
                  RadioListTile<String>(
                    value: 'UPI',
                    groupValue: _paymentMode,
                    activeColor: const Color(0xFFE87A24),
                    secondary: CircleAvatar(backgroundColor: Colors.purple.shade50, child: const Icon(Icons.account_balance, color: Colors.purple)),
                    title: const Text('UPI', style: TextStyle(fontWeight: FontWeight.bold)),
                    onChanged: (val) => setState(() => _paymentMode = val!),
                  ),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE87A24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: _submit,
                child: const Text('Save Donation', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ==================== 7. ADD EXPENSE SCREEN ====================

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  String _paymentMode = 'Cash';
  final _categoryController = TextEditingController();
  final _amountController = TextEditingController();

  void _submit() {
    final category = _categoryController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (category.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('దయచేసి ఖర్చు వివరాలు మరియు సరైన మొత్తం నమోదు చేయండి.')));
      return;
    }
    AppState().addExpense(category, amount, _paymentMode);
    _categoryController.clear();
    _amountController.clear();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Expense Added Successfully!')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Expense', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFFDF8F2),
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  TextField(
                    controller: _categoryController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.category, color: Color(0xFFE87A24)),
                      hintText: 'Category (పూజ సామాగ్రి, డెకరేషన్, అన్నదానం)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.currency_rupee, color: Color(0xFFE87A24)),
                      hintText: 'Amount (మొత్తం)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  RadioListTile<String>(
                    value: 'Cash',
                    groupValue: _paymentMode,
                    activeColor: const Color(0xFFE87A24),
                    secondary: CircleAvatar(backgroundColor: Colors.green.shade50, child: const Icon(Icons.payments, color: Colors.green)),
                    title: const Text('Cash', style: TextStyle(fontWeight: FontWeight.bold)),
                    onChanged: (val) => setState(() => _paymentMode = val!),
                  ),
                  RadioListTile<String>(
                    value: 'UPI',
                    groupValue: _paymentMode,
                    activeColor: const Color(0xFFE87A24),
                    secondary: CircleAvatar(backgroundColor: Colors.purple.shade50, child: const Icon(Icons.account_balance, color: Colors.purple)),
                    title: const Text('UPI', style: TextStyle(fontWeight: FontWeight.bold)),
                    onChanged: (val) => setState(() => _paymentMode = val!),
                  ),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE87A24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: _submit,
                child: const Text('Save', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ==================== 8. REPORTS SCREEN ====================

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFFDF8F2),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: const Color(0xFFF2ECE4), borderRadius: BorderRadius.circular(24)),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(color: const Color(0xFFE87A24), borderRadius: BorderRadius.circular(20)),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.calendar_today, size: 14, color: Colors.white),
                          SizedBox(width: 6),
                          Text('Today', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.description, size: 14, color: Colors.grey),
                          SizedBox(width: 6),
                          Text('Final', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('COLLECTIONS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
                  const SizedBox(height: 8),
                  _buildReportRow(Icons.payments, Colors.green, 'Cash Collection', '₹${state.totalCashCollection.toStringAsFixed(2)}'),
                  _buildReportRow(Icons.account_balance, Colors.purple, 'UPI Collection', '₹${state.totalUpiCollection.toStringAsFixed(2)}'),
                  const Divider(),
                  _buildReportTotalRow('Total Collection', '₹${state.totalCollection.toStringAsFixed(2)}'),
                  const SizedBox(height: 16),

                  Text('EXPENSES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
                  const SizedBox(height: 8),
                  _buildReportRow(Icons.payments, Colors.red, 'Cash Expense', '₹${state.totalCashExpense.toStringAsFixed(2)}'),
                  _buildReportRow(Icons.account_balance, Colors.red, 'UPI Expense', '₹${state.totalUpiExpense.toStringAsFixed(2)}'),
                  const Divider(),
                  _buildReportTotalRow('Total Expense', '₹${state.totalExpense.toStringAsFixed(2)}'),
                  const SizedBox(height: 16),

                  Text('BALANCES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
                  const SizedBox(height: 8),
                  _buildReportRow(Icons.payments, Colors.green, 'Cash Balance', '₹${state.cashBalance.toStringAsFixed(2)}'),
                  _buildReportRow(Icons.account_balance, Colors.purple, 'UPI Balance', '₹${state.upiBalance.toStringAsFixed(2)}'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(color: const Color(0xFFFFF4E5), borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Balance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text('₹${state.totalBalance.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFE87A24))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Color(0xFFE87A24)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    icon: const Icon(Icons.picture_as_pdf, color: Color(0xFFE87A24)),
                    label: const Text('Export PDF', style: TextStyle(color: Color(0xFFE87A24), fontWeight: FontWeight.bold)),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Report generated successfully!')));
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: const Color(0xFF25D366),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    icon: const Icon(Icons.chat, color: Colors.white),
                    label: const Text('WhatsApp', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sharing to WhatsApp...')));
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildReportRow(IconData icon, Color iconColor, String title, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          CircleAvatar(radius: 12, backgroundColor: iconColor.withOpacity(0.1), child: Icon(icon, size: 14, color: iconColor)),
          const SizedBox(width: 10),
          Text(title, style: TextStyle(color: Colors.grey.shade700, fontSize: 13, fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  static Widget _buildReportTotalRow(String title, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.green)),
      ],
    );
  }
}

// ==================== 9. COMMITTEE MEMBERS SCREEN ====================

class CommitteeMembersScreen extends StatelessWidget {
  const CommitteeMembersScreen({super.key});

  final List<CommitteeMember> members = const [
    CommitteeMember(name: 'MALA HARI KRISHNA', role: 'PRESIDENT', phone: '9347799023', cardColor: Color(0xFFB5EAD7)),
    CommitteeMember(name: 'HARI KRISHNA', role: 'CHAIRMAN', phone: '9390986396', cardColor: Color(0xFFC7E9B0)),
    CommitteeMember(name: 'MYATHARI GANESH', role: 'COORDINATOR', phone: '6300017753', cardColor: Color(0xFFFFDFD3)),
    CommitteeMember(name: 'CHARAN', role: 'SECRETARY', phone: '8369850975', cardColor: Color(0xFFD0D1FF)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('COMMITTEE MEMBERS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF3F51B5),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.more_vert, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: ListView.separated(
        itemCount: members.length,
        separatorBuilder: (context, index) => const Divider(height: 1, color: Colors.grey),
        itemBuilder: (context, index) {
          final member = members[index];
          return Container(
            color: member.cardColor,
            child: Row(
              children: [
                Container(
                  width: 100,
                  height: 110,
                  color: Colors.black12,
                  child: const Icon(Icons.person, size: 55, color: Colors.white70),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(member.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const SizedBox(height: 4),
                      Text(member.role, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.redAccent)),
                      const SizedBox(height: 4),
                      Text('Ph No : ${member.phone}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ==================== 10. SCHEDULE SCREEN ====================

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  final List<ScheduleItem> schedule = const [
    ScheduleItem(date: '13 Sep', title: 'Karra Puja (కర్ర పూజ)', time: '09:00 AM'),
    ScheduleItem(date: '14 Sep', title: 'Ganesh Puja & Prathistapana', time: '10:30 AM'),
    ScheduleItem(date: '18 Sep', title: 'Maha Annadanam (మహా అన్నదానం)', time: '12:30 PM'),
    ScheduleItem(date: '19 Sep', title: 'Bhajana & Sangeetha Vibhavari', time: '07:00 PM'),
    ScheduleItem(date: '21 Sep', title: 'Utti Program & Games (ఉట్టి ఉత్సవం)', time: '04:00 PM'),
    ScheduleItem(date: '22 Sep', title: 'Ganesh Nimajjanam (శోభాయాత్ర)', time: '02:00 PM'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SVUC 2026 Celebrations', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFE87A24),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: schedule.length,
        itemBuilder: (context, index) {
          final item = schedule[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFFFF2E5), borderRadius: BorderRadius.circular(8)),
                child: Text(item.date, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE87A24))),
              ),
              title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('సమయం: ${item.time}'),
            ),
          );
        },
      ),
    );
  }
}

// ==================== 11. PUJA INVENTORY SCREEN ====================

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  final List<InventoryItem> items = const [
    InventoryItem(name: 'Shyamiyana & Tent Set', qty: '1 Set', status: 'Booked'),
    InventoryItem(name: 'Mic & Sound System', qty: '1 Unit', status: 'Ready'),
    InventoryItem(name: 'Lighting & Serial Sets', qty: '20 Sets', status: 'Pending'),
    InventoryItem(name: 'Prasadam Vessels (గిన్నెలు)', qty: '8 Big', status: 'Available'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Puja Inventory', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: Colors.teal, child: Icon(Icons.inventory, color: Colors.white)),
              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Quantity: ${item.qty}'),
              trailing: Chip(
                label: Text(item.status, style: const TextStyle(color: Colors.white, fontSize: 11)),
                backgroundColor: Colors.teal.shade700,
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==================== 12. GALLERY SCREEN ====================

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SVUC Gallery', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.pink,
        centerTitle: true,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.image, size: 48, color: Colors.pinkAccent),
                  const SizedBox(height: 8),
                  Text('Event Photo ${index + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==================== 13. ADMIN LOGIN SCREEN ====================

class AdminLoginScreen extends StatelessWidget {
  const AdminLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userController = TextEditingController();
    final passController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Portal', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFFDF8F2),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(radius: 40, backgroundColor: Color(0xFFFFF2E5), child: Icon(Icons.security, size: 40, color: Color(0xFFE87A24))),
            const SizedBox(height: 24),
            TextField(
              controller: userController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.person),
                hintText: 'Username / Email',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passController,
              obscureText: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.lock),
                hintText: 'Password',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE87A24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () {
                  if (userController.text.trim() == 'admin' && passController.text.trim() == '1234') {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Admin Login Successful!')));
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid Credentials (Use: admin / 1234)')));
                  }
                },
                child: const Text('Login', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
