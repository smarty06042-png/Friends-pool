 'package:flutter/material.dart';

void main() => runApp(const FriendsPoolApp());

const navy = Color(0xFF14243A);
const teal = Color(0xFF12A895);
const pale = Color(0xFFF3F6F8);

class FriendsPoolApp extends StatelessWidget {
  const FriendsPoolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Friends Pool',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pale,
        colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: navy),
        appBarTheme: const AppBarTheme(
          backgroundColor: pale,
          foregroundColor: navy,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const MainShell(),
    );
  }
}

class Expense {
  Expense({
    required this.title,
    required this.amount,
    required this.paidBy,
    required this.group,
    required this.date,
  });
  final String title;
  final double amount;
  final String paidBy;
  final String group;
  final DateTime date;
}

class GroupInfo {
  GroupInfo(this.name, this.members, this.emoji);
  final String name;
  final int members;
  final String emoji;
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedTab = 0;
  final List<GroupInfo> groups = [
    GroupInfo('Friends Circle', 20, '🥳'),
    GroupInfo('Weekend Gang', 12, '🌴'),
    GroupInfo('Family Get-togethers', 15, '🏡'),
  ];
  final List<Expense> expenses = [
    Expense(title: 'Dinner at restaurant', amount: 6400, paidBy: 'Anil', group: 'Friends Circle', date: DateTime.now()),
    Expense(title: 'Resort booking advance', amount: 5000, paidBy: 'Vishal', group: 'Weekend Gang', date: DateTime.now().subtract(const Duration(days: 1))),
    Expense(title: 'Snacks & refreshments', amount: 1850, paidBy: 'Rahul', group: 'Friends Circle', date: DateTime.now().subtract(const Duration(days: 2))),
  ];

  double get totalSpent => expenses.fold(0, (sum, e) => sum + e.amount);

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(groups: groups, expenses: expenses, totalSpent: totalSpent,
        onAddExpense: _addExpense, onOpenGroups: () => setState(() => selectedTab = 1)),
      GroupsPage(groups: groups, onCreate: _createGroup),
      ActivityPage(expenses: expenses),
      const ProfilePage(),
    ];
    return Scaffold(
      body: SafeArea(child: pages[selectedTab]),
      floatingActionButton: selectedTab == 0 || selectedTab == 2
          ? FloatingActionButton.extended(
              backgroundColor: teal,
              foregroundColor: Colors.white,
              onPressed: _addExpense,
              icon: const Icon(Icons.add),
              label: const Text('Add expense'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (i) => setState(() => selectedTab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups), label: 'Groups'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Activity'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Future<void> _addExpense() async {
    final result = await showModalBottomSheet<Expense>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddExpenseSheet(groupNames: groups.map((g) => g.name).toList()),
    );
    if (result != null) setState(() => expenses.insert(0, result));
  }

  Future<void> _createGroup() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create a group'),
        content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'e.g. Goa Trip 2027')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            final value = controller.text.trim();
            if (value.isNotEmpty) Navigator.pop(ctx, value);
          }, child: const Text('Create')),
        ],
      ),
    );
    if (name != null) setState(() => groups.add(GroupInfo(name, 1, '✨')));
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.groups, required this.expenses, required this.totalSpent, required this.onAddExpense, required this.onOpenGroups});
  final List<GroupInfo> groups;
  final List<Expense> expenses;
  final double totalSpent;
  final VoidCallback onAddExpense;
  final VoidCallback onOpenGroups;

  String money(double n) => '₹${n.toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 100), children: [
      Row(children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.diversity_3, color: Colors.white)),
        const SizedBox(width: 12),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('FRIENDS POOL', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2, color: navy, fontSize: 17)),
          Text('Every expense. Every friend.', style: TextStyle(color: Colors.black54, fontSize: 12)),
        ])),
        IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none, color: navy)),
      ]),
      const SizedBox(height: 24),
      const Text('Good to see you 👋', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: navy)),
      const Text('Your groups, expenses and balances in one place.', style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [navy, Color(0xFF274866)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('TOTAL GROUP SPENDING', style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1.1, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(money(totalSpent), style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          Row(children: [
            const Icon(Icons.groups_2_outlined, color: Colors.white70, size: 18),
            const SizedBox(width: 7),
            Text('${groups.length} active groups', style: const TextStyle(color: Colors.white70)),
            const Spacer(),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(color: teal, borderRadius: BorderRadius.circular(20)), child: const Text('Overview', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12))),
          ]),
        ]),
      ),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: _metric('You owe', '₹0', Icons.arrow_upward_rounded, const Color(0xFFFFF1E8))),
        const SizedBox(width: 12),
        Expanded(child: _metric('You get back', '₹0', Icons.arrow_downward_rounded, const Color(0xFFE6F7F3))),
      ]),
      const SizedBox(height: 26),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Your groups', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: navy)),
        TextButton(onPressed: onOpenGroups, child: const Text('See all')),
      ]),
      ...groups.take(3).map((g) => _groupTile(g)),
      const SizedBox(height: 18),
      const Text('Recent expenses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: navy)),
      const SizedBox(height: 8),
      if (expenses.isEmpty) const Text('No expenses yet. Add your first one!', style: TextStyle(color: Colors.black54)),
      ...expenses.take(4).map((e) => _expenseTile(e)),
    ]);
  }

  Widget _metric(String title, String value, IconData icon, Color bg) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
    child: Row(children: [
      CircleAvatar(backgroundColor: bg, child: Icon(icon, color: navy, size: 18)),
      const SizedBox(width: 9),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Colors.black54, fontSize: 11)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: navy)),
      ])),
    ]),
  );

  Widget _groupTile(GroupInfo g) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Row(children: [
      CircleAvatar(backgroundColor: const Color(0xFFEAF3F3), child: Text(g.emoji, style: const TextStyle(fontSize: 20))),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(g.name, style: const TextStyle(fontWeight: FontWeight.w700, color: navy)),
        Text('${g.members} members', style: const TextStyle(color: Colors.black54, fontSize: 12)),
      ])),
      const Icon(Icons.chevron_right, color: Colors.black38),
    ]),
  );

  Widget _expenseTile(Expense e) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
    child: Row(children: [
      const CircleAvatar(backgroundColor: Color(0xFFEAF3F3), child: Icon(Icons.receipt_long, color: teal)),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(e.title, style: const TextStyle(fontWeight: FontWeight.w700, color: navy)),
        Text('${e.group} · Paid by ${e.paidBy}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ])),
      Text(money(e.amount), style: const TextStyle(fontWeight: FontWeight.w800, color: navy)),
    ]),
  );
}

class GroupsPage extends StatelessWidget {
  const GroupsPage({super.key, required this.groups, required this.onCreate});
  final List<GroupInfo> groups;
  final VoidCallback onCreate;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My groups', style: TextStyle(fontWeight: FontWeight.w800))),
    floatingActionButton: FloatingActionButton.extended(onPressed: onCreate, backgroundColor: teal, foregroundColor: Colors.white, icon: const Icon(Icons.add), label: const Text('New group')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Keep every circle organised.', style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 16),
      ...groups.map((g) => Card(color: Colors.white, elevation: 0, child: ListTile(
        leading: CircleAvatar(backgroundColor: const Color(0xFFEAF3F3), child: Text(g.emoji)),
        title: Text(g.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('${g.members} members · Shared expenses'),
        trailing: const Icon(Icons.chevron_right),
      ))),
    ]),
  );
}

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key, required this.expenses});
  final List<Expense> expenses;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Activity', style: TextStyle(fontWeight: FontWeight.w800))),
    body: expenses.isEmpty
      ? const Center(child: Text('Your expense activity will appear here.'))
      : ListView(padding: const EdgeInsets.all(20), children: expenses.map((e) => Card(
          color: Colors.white, elevation: 0, child: ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFFEAF3F3), child: Icon(Icons.receipt, color: teal)),
            title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${e.group} · Paid by ${e.paidBy}'),
            trailing: Text('₹${e.amount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        )).toList()),
  );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My profile', style: TextStyle(fontWeight: FontWeight.w800))),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const CircleAvatar(radius: 38, backgroundColor: navy, child: Icon(Icons.person, color: Colors.white, size: 38)),
      const SizedBox(height: 12),
      const Center(child: Text('Guest User', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: navy))),
      const Center(child: Text('Your Friends Pool account', style: TextStyle(color: Colors.black54))),
      const SizedBox(height: 24),
      const ListTile(leading: Icon(Icons.currency_rupee), title: Text('Default currency'), subtitle: Text('Indian Rupee (INR)')),
      const ListTile(leading: Icon(Icons.language), title: Text('Language'), subtitle: Text('English')),
      const ListTile(leading: Icon(Icons.lock_outline), title: Text('Privacy & security'), subtitle: Text('Cloud account setup pending')),
      const ListTile(leading: Icon(Icons.workspace_premium_outlined), title: Text('Upgrade to Premium'), subtitle: Text('Coming in a future version')),
      const SizedBox(height: 12),
      const Text('Prototype version · 0.1.0', textAlign: TextAlign.center, style: TextStyle(color: Colors.black45, fontSize: 12)),
    ]),
  );
}

class AddExpenseSheet extends StatefulWidget {
  const AddExpenseSheet({super.key, required this.groupNames});
  final List<String> groupNames;
  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final paidByController = TextEditingController(text: 'Anil');
  String? selectedGroup;
  String splitType = 'Equally';

  @override
  void initState() {
    super.initState();
    selectedGroup = widget.groupNames.isNotEmpty ? widget.groupNames.first : null;
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    paidByController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(color: pale, borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(5)))),
        const SizedBox(height: 18),
        const Text('Add an expense', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: navy)),
        const SizedBox(height: 16),
        TextField(controller: titleController, decoration: const InputDecoration(labelText: 'What was it for?', hintText: 'Dinner, resort, travel...')),
        const SizedBox(height: 12),
        TextField(controller: amountController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount', prefixText: '₹ ')),
        const SizedBox(height: 12),
        TextField(controller: paidByController, decoration: const InputDecoration(labelText: 'Paid by')),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: selectedGroup,
          decoration: const InputDecoration(labelText: 'Group'),
          items: widget.groupNames.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
          onChanged: (v) => setState(() => selectedGroup = v),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: splitType,
          decoration: const InputDecoration(labelText: 'Split method'),
          items: const ['Equally', 'Custom (coming soon)'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => setState(() => splitType = v ?? 'Equally'),
        ),
        const SizedBox(height: 18),
        SizedBox(width: double.infinity, child: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: teal, padding: const EdgeInsets.symmetric(vertical: 15)),
          onPressed: () {
            final title = titleController.text.trim();
            final amount = double.tryParse(amountController.text.trim());
            final payer = paidByController.text.trim();
            if (title.isEmpty || amount == null || amount <= 0 || payer.isEmpty || selectedGroup == null || splitType != 'Equally') {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter valid details. Custom split will be enabled in the next build.')));
              return;
            }
            Navigator.pop(context, Expense(title: title, amount: amount, paidBy: payer, group: selectedGroup!, date: DateTime.now()));
          },
          child: const Text('Save expense', style: TextStyle(fontWeight: FontWeight.w800)),
        )),
      ])),
    ),
  );
}
