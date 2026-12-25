import 'package:flutter/material.dart';

void main() => runApp(const MosjidHisabApp());

class MosjidHisabApp extends StatelessWidget {
  const MosjidHisabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'মসজিদ হিসাব',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF145C43)),
        scaffoldBackgroundColor: const Color(0xFFF5F7F5),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

enum TxType { income, expense }
enum TxStatus { pending, approved, rejected }

class MosqueTransaction {
  MosqueTransaction({
    required this.id,
    required this.type,
    required this.category,
    required this.amount,
    required this.date,
    required this.note,
    required this.addedBy,
    this.status = TxStatus.pending,
  });

  final int id;
  final TxType type;
  final String category;
  final int amount;
  final DateTime date;
  final String note;
  final String addedBy;
  TxStatus status;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  int nextId = 4;
  final List<MosqueTransaction> transactions = [
    MosqueTransaction(id: 1, type: TxType.income, category: 'জুমার দিনের দান',
      amount: 5000, date: DateTime(2026, 12, 20), note: 'জুমার অনুদান',
      addedBy: 'কোষাধ্যক্ষ', status: TxStatus.approved),
    MosqueTransaction(id: 2, type: TxType.expense, category: 'বিদ্যুৎ বিল',
      amount: 2000, date: DateTime(2026, 12, 19), note: 'ডিসেম্বর মাসের বিল',
      addedBy: 'হিসাব সহকারী', status: TxStatus.approved),
    MosqueTransaction(id: 3, type: TxType.income, category: 'সাধারণ অনুদান',
      amount: 1500, date: DateTime(2026, 12, 25), note: 'নগদ অনুদান',
      addedBy: 'হিসাব সহকারী'),
  ];

  int get totalIncome => transactions.where((t) => t.status == TxStatus.approved && t.type == TxType.income).fold(0, (s, t) => s + t.amount);
  int get totalExpense => transactions.where((t) => t.status == TxStatus.approved && t.type == TxType.expense).fold(0, (s, t) => s + t.amount);
  int get balance => totalIncome - totalExpense;
  int get pendingCount => transactions.where((t) => t.status == TxStatus.pending).length;

  String money(int n) => '৳ ${n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  void addTransaction(TxType type) {
    showDialog(
      context: context,
      builder: (_) => AddTransactionDialog(
        type: type,
        onSave: (category, amount, note) {
          setState(() {
            transactions.insert(0, MosqueTransaction(
              id: nextId++, type: type, category: category, amount: amount,
              date: DateTime.now(), note: note, addedBy: 'লগইন সদস্য',
            ));
          });
        },
      ),
    );
  }

  void decide(MosqueTransaction tx, TxStatus status) {
    setState(() => tx.status = status);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(status == TxStatus.approved ? 'হিসাব অনুমোদন করা হয়েছে' : 'হিসাব বাতিল করা হয়েছে')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      dashboard(),
      transactionList(),
      approvals(),
      reports(),
      members(),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF145C43),
        foregroundColor: Colors.white,
        title: const Row(children: [
          Icon(Icons.mosque_outlined),
          SizedBox(width: 10),
          Text('মসজিদ হিসাব', style: TextStyle(fontWeight: FontWeight.bold)),
        ]),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none))],
      ),
      body: pages[tab],
      floatingActionButton: tab == 0 || tab == 1 ? FloatingActionButton.extended(
        backgroundColor: const Color(0xFF145C43),
        foregroundColor: Colors.white,
        onPressed: () => showModalBottomSheet(
          context: context,
          builder: (_) => SafeArea(child: Wrap(children: [
            ListTile(leading: const Icon(Icons.add_circle, color: Colors.green), title: const Text('নতুন আয় যোগ করুন'), onTap: () { Navigator.pop(context); addTransaction(TxType.income); }),
            ListTile(leading: const Icon(Icons.remove_circle, color: Colors.red), title: const Text('নতুন ব্যয় যোগ করুন'), onTap: () { Navigator.pop(context); addTransaction(TxType.expense); }),
          ])),
        ),
        icon: const Icon(Icons.add), label: const Text('নতুন হিসাব'),
      ) : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'হোম'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'লেনদেন'),
          NavigationDestination(icon: Icon(Icons.fact_check_outlined), label: 'অনুমোদন'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'রিপোর্ট'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'সদস্য'),
        ],
      ),
    );
  }

  Widget dashboard() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('আসসালামু আলাইকুম', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    const SizedBox(height: 4),
    Text('মসজিদের নগদ হিসাবের সারসংক্ষেপ', style: TextStyle(color: Colors.grey.shade700)),
    const SizedBox(height: 16),
    Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFF145C43), borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('বর্তমান নগদ জমা', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 6),
        Text(money(balance), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _whiteStat('মোট অনুমোদিত আয়', money(totalIncome), Icons.trending_up)),
          Expanded(child: _whiteStat('মোট অনুমোদিত ব্যয়', money(totalExpense), Icons.trending_down)),
        ]),
      ]),
    ),
    const SizedBox(height: 14),
    Row(children: [
      Expanded(child: _actionCard('আয় যোগ করুন', Icons.add_circle_outline, Colors.green, () => addTransaction(TxType.income))),
      const SizedBox(width: 12),
      Expanded(child: _actionCard('ব্যয় যোগ করুন', Icons.remove_circle_outline, Colors.red, () => addTransaction(TxType.expense))),
    ]),
    const SizedBox(height: 18),
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      const Text('সাম্প্রতিক লেনদেন', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      TextButton(onPressed: () => setState(() => tab = 1), child: const Text('সব দেখুন')),
    ]),
    ...transactions.take(4).map(transactionTile),
    const SizedBox(height: 12),
    Card(child: ListTile(
      leading: const CircleAvatar(child: Icon(Icons.pending_actions)),
      title: const Text('অনুমোদনের অপেক্ষায়'),
      subtitle: Text('$pendingCountটি হিসাব পর্যালোচনা বাকি'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => setState(() => tab = 2),
    )),
  ]);

  Widget _whiteStat(String label, String value, IconData icon) => Row(children: [
    Icon(icon, color: Colors.white70, size: 18),
    const SizedBox(width: 6),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ])),
  ]);

  Widget _actionCard(String title, IconData icon, Color color, VoidCallback onTap) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
        child: Column(children: [Icon(icon, color: color, size: 30), const SizedBox(height: 8), Text(title, style: const TextStyle(fontWeight: FontWeight.w600))])),
    ),
  );

  Widget transactionList() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('সকল লেনদেন', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    const SizedBox(height: 10),
    ...transactions.map(transactionTile),
  ]);

  Widget approvals() {
    final pending = transactions.where((t) => t.status == TxStatus.pending).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('অনুমোদন ব্যবস্থাপনা', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      const Text('সভাপতি বা অনুমোদিত দায়িত্বপ্রাপ্ত সদস্য এখানে হিসাব যাচাই করবেন।'),
      const SizedBox(height: 12),
      if (pending.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(20), child: Center(child: Text('অনুমোদনের অপেক্ষায় কোনো হিসাব নেই')))),
      ...pending.map((tx) => Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tx.category, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text('${tx.type == TxType.income ? 'আয়' : 'ব্যয়'} • ${money(tx.amount)} • ${tx.addedBy}'),
        if (tx.note.isNotEmpty) Text(tx.note, style: TextStyle(color: Colors.grey.shade700)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => decide(tx, TxStatus.rejected), child: const Text('বাতিল'))),
          const SizedBox(width: 8),
          Expanded(child: FilledButton(onPressed: () => decide(tx, TxStatus.approved), child: const Text('অনুমোদন'))),
        ]),
      ])))),
    ]);
  }

  Widget reports() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('হিসাবের রিপোর্ট', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    _reportRow('মোট অনুমোদিত আয়', totalIncome, Colors.green),
    _reportRow('মোট অনুমোদিত ব্যয়', totalExpense, Colors.red),
    _reportRow('বর্তমান নগদ জমা', balance, const Color(0xFF145C43)),
    const SizedBox(height: 12),
    const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('এই প্রাথমিক সংস্করণে রিপোর্টের সারাংশ দেখানো হচ্ছে। PDF/Excel ডাউনলোড এবং তারিখভিত্তিক রিপোর্ট পরবর্তী সংস্করণে যুক্ত হবে।'))),
  ]);

  Widget _reportRow(String label, int value, Color color) => Card(child: ListTile(
    title: Text(label), trailing: Text(money(value), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
  ));

  Widget members() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('সদস্য ও দায়িত্ব', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('প্রস্তাবিত ভূমিকা ও অনুমতি'),
    _member('সভাপতি', 'সব হিসাব দেখা ও অনুমোদন', Icons.verified_user),
    _member('সাধারণ সম্পাদক', 'হিসাব পরিচালনা ও রিপোর্ট দেখা', Icons.admin_panel_settings),
    _member('কোষাধ্যক্ষ', 'আয়-ব্যয় যোগ ও রিপোর্ট দেখা', Icons.account_balance_wallet),
    _member('হিসাব সহকারী', 'নতুন লেনদেন জমা দেওয়া', Icons.edit_note),
    _member('নিরীক্ষক', 'হিসাব দেখা ও যাচাই', Icons.fact_check),
    const Card(child: Padding(padding: EdgeInsets.all(14), child: Text('সদস্য আমন্ত্রণ, ফোন নম্বর দিয়ে লগইন এবং প্রকৃত ভূমিকা-ভিত্তিক নিরাপত্তা Firebase সংযোগের পর চালু হবে.'))),
  ]);

  Widget _member(String name, String role, IconData icon) => Card(child: ListTile(leading: CircleAvatar(child: Icon(icon)), title: Text(name), subtitle: Text(role)));

  Widget transactionTile(MosqueTransaction tx) {
    final isIncome = tx.type == TxType.income;
    final statusText = switch (tx.status) {
      TxStatus.pending => 'অনুমোদনের অপেক্ষায়',
      TxStatus.approved => 'অনুমোদিত',
      TxStatus.rejected => 'বাতিল',
    };
    final statusColor = switch (tx.status) {
      TxStatus.pending => Colors.orange,
      TxStatus.approved => Colors.green,
      TxStatus.rejected => Colors.red,
    };
    return Card(
      child: ListTile(
        leading: CircleAvatar(backgroundColor: (isIncome ? Colors.green : Colors.red).withOpacity(.12),
          child: Icon(isIncome ? Icons.arrow_downward : Icons.arrow_upward, color: isIncome ? Colors.green : Colors.red)),
        title: Text(tx.category, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${tx.date.day}/${tx.date.month}/${tx.date.year} • $statusText', style: TextStyle(color: statusColor, fontSize: 12)),
        trailing: Text('${isIncome ? '+' : '-'} ${money(tx.amount)}', style: TextStyle(color: isIncome ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class AddTransactionDialog extends StatefulWidget {
  const AddTransactionDialog({super.key, required this.type, required this.onSave});
  final TxType type;
  final void Function(String category, int amount, String note) onSave;
  @override
  State<AddTransactionDialog> createState() => _AddTransactionDialogState();
}

class _AddTransactionDialogState extends State<AddTransactionDialog> {
  final amount = TextEditingController();
  final note = TextEditingController();
  String category = '';
  final incomeCategories = ['জুমার দিনের দান', 'সাধারণ অনুদান', 'মসজিদ উন্নয়ন তহবিল', 'যাকাত/সদকা', 'অন্যান্য আয়'];
  final expenseCategories = ['ইমাম/মুয়াজ্জিনের বেতন', 'বিদ্যুৎ বিল', 'পানি বিল', 'পরিষ্কার-পরিচ্ছন্নতা', 'মেরামত', 'অন্যান্য ব্যয়'];

  @override
  void initState() {
    super.initState();
    category = (widget.type == TxType.income ? incomeCategories : expenseCategories).first;
  }

  @override
  void dispose() { amount.dispose(); note.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isIncome = widget.type == TxType.income;
    return AlertDialog(
      title: Text(isIncome ? 'নতুন আয় যোগ করুন' : 'নতুন ব্যয় যোগ করুন'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        DropdownButtonFormField<String>(
          value: category,
          decoration: const InputDecoration(labelText: 'খাত', border: OutlineInputBorder()),
          items: (isIncome ? incomeCategories : expenseCategories).map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => setState(() => category = v ?? category),
        ),
        const SizedBox(height: 12),
        TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'টাকার পরিমাণ', prefixText: '৳ ', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: note, maxLines: 2, decoration: const InputDecoration(labelText: 'বিবরণ / মন্তব্য', border: OutlineInputBorder())),
        const SizedBox(height: 8),
        const Text('জমা দিলে এটি অনুমোদনের অপেক্ষায় থাকবে।', style: TextStyle(fontSize: 12, color: Colors.orange)),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('বাতিল')),
        FilledButton(onPressed: () {
          final value = int.tryParse(amount.text.trim());
          if (value == null || value <= 0) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('সঠিক টাকার পরিমাণ লিখুন')));
            return;
          }
          widget.onSave(category, value, note.text.trim());
          Navigator.pop(context);
        }, child: const Text('জমা দিন')),
      ],
    );
  }
}
