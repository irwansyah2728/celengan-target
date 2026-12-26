import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

const bg = Color(0xFF101713);
const panel = Color(0xFF1B2720);
const accent = Color(0xFF9DBB76);

/// Membungkus game strategi dengan temanya sendiri.
class PerangStrategi extends StatelessWidget {
  const PerangStrategi({super.key});

  @override
  Widget build(BuildContext context) => Theme(
        data: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: bg,
          colorScheme: const ColorScheme.dark(
              primary: accent, secondary: Color(0xFF6F8F67), surface: panel),
          appBarTheme: const AppBarTheme(
              backgroundColor: bg, foregroundColor: Colors.white, elevation: 0),
          cardTheme: CardThemeData(
              color: panel,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        ),
        child: const GameHome(),
      );
}

class GameState {
  String country;
  int turn;
  int treasury;
  int stability;
  int research;
  int industry;
  int defense;
  int reputation;
  String news;

  GameState({
    required this.country, this.turn = 1, this.treasury = 1200,
    this.stability = 75, this.research = 10, this.industry = 1,
    this.defense = 1, this.reputation = 50,
    this.news = 'Your administration has begun its first term.',
  });

  Map<String, dynamic> toJson() => {
    'country': country, 'turn': turn, 'treasury': treasury,
    'stability': stability, 'research': research, 'industry': industry,
    'defense': defense, 'reputation': reputation, 'news': news,
  };

  factory GameState.fromJson(Map<String, dynamic> j) => GameState(
    country: j['country'] as String,
    turn: j['turn'] as int,
    treasury: j['treasury'] as int,
    stability: j['stability'] as int,
    research: j['research'] as int,
    industry: j['industry'] as int,
    defense: j['defense'] as int,
    reputation: j['reputation'] as int,
    news: j['news'] as String,
  );
}

class GameHome extends StatefulWidget {
  const GameHome({super.key});
  @override
  State<GameHome> createState() => _GameHomeState();
}

class _GameHomeState extends State<GameHome> {
  GameState? game;
  int tab = 0;
  bool busy = true;

  @override
  void initState() {
    super.initState();
    _loadMostRecent();
  }

  Future<void> _loadMostRecent() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('war_save_0');
    if (raw != null) {
      try { game = GameState.fromJson(jsonDecode(raw)); } catch (_) {}
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _save(int slot, {bool notify = true}) async {
    if (game == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('war_save_$slot', jsonEncode(game!.toJson()));
    if (notify && mounted) _message('Game saved to slot ${slot + 1}.');
  }

  Future<void> _loadSlot(int slot) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('war_save_$slot');
    if (raw == null) { _message('Slot ${slot + 1} is empty.'); return; }
    try {
      setState(() { game = GameState.fromJson(jsonDecode(raw)); tab = 0; });
      await _save(0, notify: false);
      _message('Loaded slot ${slot + 1}.');
    } catch (_) { _message('Could not read this save.'); }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  void _newGame(String country) {
    setState(() {
      game = GameState(country: country);
      tab = 0;
    });
    _save(0, notify: false);
  }

  void _nextTurn() {
    if (game == null) return;
    setState(() {
      final g = game!;
      g.turn++;
      final income = 120 + g.industry * 45;
      g.treasury += income - 80;
      g.stability = (g.stability + (g.reputation >= 50 ? 1 : -1)).clamp(0, 100);
      g.research += 2 + g.industry;
      g.news = 'Turn ${g.turn}: national revenue was $income credits. '
          'Research progress increased by ${2 + g.industry}.';
    });
    _save(0, notify: false);
  }

  void _upgrade(String type) {
    final g = game!;
    final cost = type == 'industry' ? 300 : type == 'defense' ? 250 : 220;
    if (g.treasury < cost) { _message('Not enough credits.'); return; }
    setState(() {
      g.treasury -= cost;
      if (type == 'industry') { g.industry++; g.news = 'Industry infrastructure upgraded.'; }
      if (type == 'defense') { g.defense++; g.news = 'National defense rating improved.'; }
      if (type == 'research') { g.research += 15; g.news = 'Research program received additional funding.'; }
    });
    _save(0, notify: false);
  }

  void _delegasi(String negara) {
    final g = game!;
    if (g.treasury < 100) { _message('Kredit tidak cukup.'); return; }
    setState(() {
      g.treasury -= 100;
      g.reputation = (g.reputation + 3).clamp(0, 100);
      g.news = 'Delegasi ke $negara diterima. Reputation +3.';
    });
    _save(0, notify: false);
    _message(g.news);
  }

  void _resolveConflict() {
    final g = game!;
    if (g.treasury < 180) { _message('At least 180 credits are required for the simulation.'); return; }
    setState(() {
      g.treasury -= 180;
      final score = g.defense + g.research ~/ 10 + g.stability ~/ 25;
      if (score >= 8) {
        g.reputation = (g.reputation + 4).clamp(0, 100);
        g.news = 'Simulation result: your country achieved its strategic objective. Reputation +4.';
      } else {
        g.stability = (g.stability - 5).clamp(0, 100);
        g.news = 'Simulation result: the objective was not achieved. Stability -5.';
      }
    });
    _save(0, notify: false);
  }

  @override
  Widget build(BuildContext context) {
    if (busy) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (game == null) return _countryPicker();
    final pages = [
      _dashboard(), _military(), _diplomacy(), _economy(), _settings(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('MODERN WARFARE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        actions: [
          IconButton(tooltip: 'Save', onPressed: () => _save(0), icon: const Icon(Icons.save_outlined)),
        ],
      ),
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Command'),
          NavigationDestination(icon: Icon(Icons.shield_outlined), label: 'Military'),
          NavigationDestination(icon: Icon(Icons.public), label: 'Diplomacy'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Economy'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'More'),
        ],
      ),
    );
  }

  Widget _countryPicker() => Scaffold(
    appBar: AppBar(title: const Text('CHOOSE YOUR NATION')),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Begin a new simulation', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Choose a fictional nation. Your progress is saved locally on this device.'),
        const SizedBox(height: 20),
        for (final c in ['Aurelia', 'North Verdan', 'Republic of Caldor', 'Eastmark'])
          Card(child: ListTile(
            leading: const Icon(Icons.flag_outlined, color: accent),
            title: Text(c),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _newGame(c),
          )),
        const Spacer(),
        const Text('OFFLINE • SINGLE PLAYER', style: TextStyle(color: accent, letterSpacing: 1.5)),
      ]),
    ),
  );

  Widget _dashboard() {
    final g = game!;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(colors: [Color(0xFF344A36), Color(0xFF1B2720)]),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('NATIONAL COMMAND', style: TextStyle(color: accent, letterSpacing: 1.5, fontSize: 11)),
          const SizedBox(height: 8),
          Text(g.country, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
          Text('TURN ${g.turn}', style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: _metric('TREASURY', '${g.treasury}', Icons.account_balance_wallet)),
            Expanded(child: _metric('STABILITY', '${g.stability}%', Icons.favorite_border)),
          ]),
        ]),
      ),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: _statCard('Research', '${g.research}', Icons.science_outlined)),
        const SizedBox(width: 10),
        Expanded(child: _statCard('Industry', 'Lv. ${g.industry}', Icons.factory_outlined)),
        const SizedBox(width: 10),
        Expanded(child: _statCard('Reputation', '${g.reputation}', Icons.military_tech_outlined)),
      ]),
      const SizedBox(height: 18),
      const Text('LATEST REPORT', style: TextStyle(color: accent, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(g.news))),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: _nextTurn, icon: const Icon(Icons.skip_next), label: const Text('ADVANCE ONE TURN')),
    ]);
  }

  Widget _metric(String title, String value, IconData icon) => Row(children: [
    Icon(icon, color: accent), const SizedBox(width: 8),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 10, color: Colors.white70)),
      Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    ]),
  ]);

  Widget _statCard(String title, String value, IconData icon) => Card(
    child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
      Icon(icon, color: accent), const SizedBox(height: 8),
      Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      Text(title, style: const TextStyle(fontSize: 10, color: Colors.white70)),
    ])),
  );

  Widget _military() {
    final g = game!;
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('MILITARY MANAGEMENT', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const Text('Kelola statistik pertahanan dalam simulasi abstrak.'),
      const SizedBox(height: 12),
      _statCard('Defense rating', '${g.defense}', Icons.shield),
      Card(child: ListTile(
        leading: const Icon(Icons.shield, color: accent),
        title: const Text('Improve national defense'),
        subtitle: const Text('Cost: 250 credits • Raises defense rating by 1'),
        trailing: const Icon(Icons.add_circle_outline),
        onTap: () => _upgrade('defense'),
      )),
      Card(child: ListTile(
        leading: const Icon(Icons.flag, color: accent),
        title: const Text('War Room simulation'),
        subtitle: const Text('Resolve a fictional, abstract strategic scenario. Cost: 180 credits.'),
        trailing: const Icon(Icons.play_circle_outline),
        onTap: _resolveConflict,
      )),
      Card(child: const ListTile(
        leading: Icon(Icons.flight, color: accent), title: Text('Air Force'),
        subtitle: Text('Air capability is represented in overall defense statistics.'),
      )),
      Card(child: const ListTile(
        leading: Icon(Icons.directions_boat, color: accent), title: Text('Navy'),
        subtitle: Text('Naval capability is represented in overall defense statistics.'),
      )),
      Card(child: const ListTile(
        leading: Icon(Icons.groups, color: accent), title: Text('Army'),
        subtitle: Text('Ground capability is represented in overall defense statistics.'),
      )),
    ]);
  }

  Widget _diplomacy() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('DIPLOMACY', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    const Text('Hubungan dengan negara fiktif dalam dunia permainan.'),
    for (final item in ['North Verdan', 'Republic of Caldor', 'Eastmark'])
      Card(child: ListTile(
        leading: const Icon(Icons.flag_outlined, color: accent),
        title: Text(item),
        subtitle: const Text('Kirim delegasi: 100 kredit, reputasi +3'),
        trailing: const Icon(Icons.handshake),
        onTap: () => _delegasi(item),
      )),
  ]);

  Widget _economy() {
    final g = game!;
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('NATIONAL ECONOMY', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      _statCard('Treasury', '${g.treasury} credits', Icons.account_balance),
      Card(child: ListTile(
        leading: const Icon(Icons.factory, color: accent),
        title: const Text('Upgrade industry'),
        subtitle: const Text('Cost: 300 credits • Increases income each turn'),
        trailing: const Icon(Icons.upgrade),
        onTap: () => _upgrade('industry'),
      )),
      Card(child: ListTile(
        leading: const Icon(Icons.science, color: accent),
        title: const Text('Fund research'),
        subtitle: const Text('Cost: 220 credits • Adds 15 research points'),
        trailing: const Icon(Icons.add),
        onTap: () => _upgrade('research'),
      )),
      Card(child: ListTile(
        leading: const Icon(Icons.trending_up, color: accent),
        title: const Text('Turn income'),
        subtitle: Text('Base income 120 + industry bonus ${g.industry * 45} credits'),
      )),
    ]);
  }

  Widget _settings() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('SAVE & SETTINGS', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    const Text('Semua data tersimpan di perangkat ini. Tidak perlu internet.'),
    const SizedBox(height: 12),
    for (int i = 0; i < 3; i++)
      Card(child: ListTile(
        leading: const Icon(Icons.save, color: accent),
        title: Text('Save Slot ${i + 1}'),
        subtitle: const Text('Simpan atau muat progres permainan'),
        trailing: PopupMenuButton<String>(
          onSelected: (v) => v == 'save' ? _save(i) : _loadSlot(i),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'save', child: Text('Save here')),
            PopupMenuItem(value: 'load', child: Text('Load this slot')),
          ],
        ),
      )),
    Card(child: const ListTile(
      leading: Icon(Icons.wifi_off, color: accent),
      title: Text('Offline mode'),
      subtitle: Text('Network access is not used by this game.'),
    )),
    Card(child: ListTile(
      leading: const Icon(Icons.restart_alt, color: Colors.orangeAccent),
      title: const Text('Start new game'),
      subtitle: const Text('Choose a new fictional nation'),
      onTap: () => setState(() => game = null),
    )),
    const SizedBox(height: 20),
    const Center(child: Text('MODERN WARFARE SIMULATOR • OFFLINE', style: TextStyle(color: accent, fontSize: 10, letterSpacing: 1))),
  ]);
}
