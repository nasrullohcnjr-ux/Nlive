import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NliveApp());
}

class NliveApp extends StatelessWidget {
  const NliveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nlive',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0E0F14),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF2E63),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const SplashGateScreen(),
    );
  }
}

/// 1. PENGECEKAN STATUS PRIVASI & SESI LOGIN
class SplashGateScreen extends StatefulWidget {
  const SplashGateScreen({super.key});

  @override
  State<SplashGateScreen> createState() => _SplashGateScreenState();
}

class _SplashGateScreenState extends State<SplashGateScreen> {
  @override
  void initState() {
    super.initState();
    _checkState();
  }

  Future<void> _checkState() async {
    final prefs = await SharedPreferences.getInstance();
    final agreed = prefs.getBool('privacy_agreed') ?? false;
    final email = prefs.getString('user_email');

    if (!mounted) return;
    if (!agreed) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PrivacyPermissionScreen()),
      );
    } else if (email == null || email.isEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const EmailLoginScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => MainMenuScreen(email: email)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

/// 2. LAYAR PERSETUJUAN PRIVASI & IZIN KAMERA / MIKROFON
class PrivacyPermissionScreen extends StatefulWidget {
  const PrivacyPermissionScreen({super.key});

  @override
  State<PrivacyPermissionScreen> createState() => _PrivacyPermissionScreenState();
}

class _PrivacyPermissionScreenState extends State<PrivacyPermissionScreen> {
  bool _checked = false;
  bool _loading = false;

  Future<void> _acceptAndRequestPermissions() async {
    if (!_checked) return;
    setState(() => _loading = true);

    await [
      Permission.camera,
      Permission.microphone,
      Permission.notification,
    ].request();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('privacy_agreed', true);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const EmailLoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Izin & Kebijakan Privasi')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Selamat Datang di Nlive',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF181A22),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const SingleChildScrollView(
                  child: Text(
                    'Ringkasan Kebijakan Privasi & Izin Nlive:\n\n'
                    '1. Email & Akun: Digunakan untuk login, keamanan akun, dan sinkronisasi saldo koin.\n'
                    '2. Kamera & Mikrofon: Hanya aktif saat Anda memulai siaran langsung (tidak merekam di latar belakang).\n'
                    '3. Transaksi Koin: Riwayat top-up diproses melalui gerbang pembayaran resmi tanpa menyimpan nomor kartu/rekening Anda.\n'
                    '4. Hak Pengguna: Anda dapat meminta penghapusan akun & data kapan saja melalui menu Akun atau email nasrullohcnjr@gmail.com.',
                    style: TextStyle(height: 1.5, color: Colors.white70),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _checked,
              onChanged: (v) => setState(() => _checked = v ?? false),
              title: const Text(
                'Saya menyetujui Kebijakan Privasi & mengizinkan akses Kamera/Mikrofon untuk siaran.',
                style: TextStyle(fontSize: 13),
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: (_checked && !_loading) ? _acceptAndRequestPermissions : null,
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Setuju & Lanjutkan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 3. LAYAR LOGIN / DAFTAR DENGAN EMAIL
class EmailLoginScreen extends StatefulWidget {
  const EmailLoginScreen({super.key});

  @override
  State<EmailLoginScreen> createState() => _EmailLoginScreenState();
}

class _EmailLoginScreenState extends State<EmailLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _isRegister = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailCtrl.text.trim();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', email);
    if (!prefs.containsKey('user_coins')) {
      await prefs.setInt('user_coins', 100);
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => MainMenuScreen(email: email)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.live_tv_rounded, size: 64, color: Color(0xFFFF2E63)),
                  const SizedBox(height: 12),
                  const Text(
                    'Nlive',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    _isRegister ? 'Daftar Akun Baru' : 'Masuk dengan Email',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white60),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Alamat Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || !v.contains('@')) return 'Masukkan email yang valid';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.length < 6) return 'Minimal 6 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: _submit,
                      child: Text(_isRegister ? 'Daftar Sekarang' : 'Masuk'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => setState(() => _isRegister = !_isRegister),
                    child: Text(
                      _isRegister
                          ? 'Sudah punya akun? Masuk di sini'
                          : 'Belum punya akun? Daftar dengan Email',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 4. MENU UTAMA (BERANDA LIVE, MULAI SIARAN, DOMPET KOIN, AKUN)
class MainMenuScreen extends StatefulWidget {
  final String email;
  const MainMenuScreen({super.key, required this.email});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  int _index = 0;
  int _coins = 100;

  @override
  void initState() {
    super.initState();
    _loadCoins();
  }

  Future<void> _loadCoins() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _coins = prefs.getInt('user_coins') ?? 100);
  }

  Future<void> _addCoins(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final updated = _coins + amount;
    await prefs.setInt('user_coins', updated);
    setState(() => _coins = updated);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _LiveFeedTab(coins: _coins, onSendGift: (cost) => _addCoins(-cost)),
      const _GoLiveTab(),
      _WalletTab(coins: _coins, onTopUp: _addCoins),
      _AccountTab(email: widget.email, coins: _coins),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nlive', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.monetization_on, color: Colors.amber, size: 18),
                const SizedBox(width: 4),
                Text('$_coins', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.videocam_outlined), selectedIcon: Icon(Icons.videocam), label: 'Live'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet), label: 'Koin'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Akun'),
        ],
      ),
    );
  }
}

class _LiveFeedTab extends StatelessWidget {
  final int coins;
  final ValueChanged<int> onSendGift;
  const _LiveFeedTab({required this.coins, required this.onSendGift});

  @override
  Widget build(BuildContext context) {
    final rooms = [
      {'title': 'Ngobrol Santai Malam Ini', 'host': '@nasrulloh_cnjr', 'viewers': '128'},
      {'title': 'Live Kuliner & Usaha Rancaekek', 'host': '@rdp_frozen', 'viewers': '84'},
      {'title': 'Cerita Perjalanan & Musik', 'host': '@bpy_official', 'viewers': '215'},
      {'title': 'Tanya Jawab Seputar Aplikasi', 'host': '@hhn0102', 'viewers': '63'},
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemCount: rooms.length,
      itemBuilder: (context, i) {
        final r = rooms[i];
        return InkWell(
          onTap: () {
            showModalBottomSheet(
              context: context,
              builder: (_) => Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(r['title']!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('Host: ${r['host']} • ${r['viewers']} penonton'),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: coins >= 10
                          ? () {
                              onSendGift(10);
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Hadiah 10 Koin terkirim!')),
                              );
                            }
                          : null,
                      icon: const Icon(Icons.card_giftcard),
                      label: const Text('Kirim Hadiah (10 Koin)'),
                    ),
                  ],
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1D28),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(6)),
                      child: const Text('LIVE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                    const Spacer(),
                    Text('${r['viewers']}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
                  ],
                ),
                const Spacer(),
                Text(r['title']!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(r['host']!, style: const TextStyle(fontSize: 12, color: Colors.white60)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GoLiveTab extends StatefulWidget {
  const _GoLiveTab();

  @override
  State<_GoLiveTab> createState() => _GoLiveTabState();
}

class _GoLiveTabState extends State<_GoLiveTab> {
  final _titleCtrl = TextEditingController();
  bool _isLive = false;

  Future<void> _toggleLive() async {
    final cam = await Permission.camera.request();
    final mic = await Permission.microphone.request();
    if (!cam.isGranted || !mic.isGranted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Izin Kamera & Mikrofon diperlukan untuk memulai siaran.')),
      );
      return;
    }
    setState(() => _isLive = !_isLive);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(_isLive ? Icons.sensors : Icons.videocam, size: 72, color: _isLive ? Colors.redAccent : Colors.white54),
          const SizedBox(height: 12),
          Text(
            _isLive ? 'Siaran Langsung Sedang Aktif' : 'Siap Mulai Siaran Langsung',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(
              labelText: 'Judul Siaran',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: _toggleLive,
              child: Text(_isLive ? 'Akhiri Siaran' : 'Mulai Live Sekarang'),
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletTab extends StatelessWidget {
  final int coins;
  final ValueChanged<int> onTopUp;
  const _WalletTab({required this.coins, required this.onTopUp});

  @override
  Widget build(BuildContext context) {
    final packages = [
      {'coins': 50, 'price': 'Rp 10.000'},
      {'coins': 150, 'price': 'Rp 25.000'},
      {'coins': 500, 'price': 'Rp 75.000'},
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1D28),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Saldo Koin Anda', style: TextStyle(color: Colors.white60)),
              const SizedBox(height: 6),
              Text('$coins Koin', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.amber)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('Top Up Koin (Simulasi Midtrans)', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ...packages.map((p) => Card(
              child: ListTile(
                leading: const Icon(Icons.monetization_on, color: Colors.amber),
                title: Text('${p['coins']} Koin'),
                subtitle: Text(p['price'] as String),
                trailing: FilledButton(
                  onPressed: () {
                    onTopUp(p['coins'] as int);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Berhasil top up ${p['coins']} Koin!')),
                    );
                  },
                  child: const Text('Beli'),
                ),
              ),
            )),
      ],
    );
  }
}

class _AccountTab extends StatelessWidget {
  final String email;
  final int coins;
  const _AccountTab({required this.email, required this.coins});

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_email');
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const EmailLoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(radius: 26, child: Icon(Icons.person)),
          title: Text(email, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('Saldo: $coins Koin • Status: Aktif'),
        ),
        const Divider(height: 32),
        ListTile(
          leading: const Icon(Icons.security),
          title: const Text('Kelola Izin Aplikasi'),
          subtitle: const Text('Kamera, Mikrofon, Notifikasi'),
          onTap: openAppSettings,
        ),
        ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: const Text('Kebijakan Privasi & Hapus Data'),
          subtitle: const Text('Kontak: nasrullohcnjr@gmail.com'),
          onTap: () {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Privasi & Penghapusan Akun'),
                content: const Text(
                  'Data akun hanya digunakan untuk layanan Nlive. Untuk penghapusan data permanen, hubungi nasrullohcnjr@gmail.com.',
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => _logout(context),
          icon: const Icon(Icons.logout),
          label: const Text('Keluar Akun'),
        ),
      ],
    );
  }
}
