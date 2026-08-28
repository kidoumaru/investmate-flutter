import 'package:flutter/material.dart';

void main() {
  runApp(const InvestMateApp());
}

// ============================================================
// DATA RIWAYAT
// ============================================================
// Class ini digunakan untuk menyimpan satu data hasil investasi.
class InvestmentHistory {
  final double initial;
  final double monthly;
  final double rate;
  final double duration;
  final double finalBalance;
  final double totalPrincipal;
  final double totalInterest;

  InvestmentHistory({
    required this.initial,
    required this.monthly,
    required this.rate,
    required this.duration,
    required this.finalBalance,
    required this.totalPrincipal,
    required this.totalInterest,
  });
}

// ============================================================
// WIDGET UTAMA APLIKASI
// ============================================================
class InvestMateApp extends StatelessWidget {
  const InvestMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'InvestMate',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF009B63),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F8F6),
      ),
      home: const MainNavigation(),
    );
  }
}

// ============================================================
// MAIN NAVIGATION
// ============================================================
// Mengatur perpindahan antara:
// 1. Beranda
// 2. Riwayat
// 3. Tentang
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  // Menyimpan seluruh riwayat perhitungan.
  final List<InvestmentHistory> _history = [];

  // ==========================================================
  // PINDAH HALAMAN
  // ==========================================================
  void _changePage(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // ==========================================================
  // MENAMBAHKAN RIWAYAT
  // ==========================================================
  void _addHistory(InvestmentHistory history) {
    setState(() {
      _history.insert(0, history);
    });
  }

  // ==========================================================
  // MENGHAPUS SEMUA RIWAYAT
  // ==========================================================
  void _clearHistory() {
    setState(() {
      _history.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Daftar halaman.
    final pages = [
      HomePage(
        onCalculationComplete: _addHistory,
      ),
      HistoryPage(
        history: _history,
        onClearHistory: _clearHistory,
      ),
      const AboutPage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),

      // ========================================================
      // NAVIGASI BAWAH
      // ========================================================
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _changePage,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline_rounded),
            selectedIcon: Icon(Icons.info_rounded),
            label: 'Tentang',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// HALAMAN BERANDA
// ============================================================
// Berisi kalkulator investasi utama.
class HomePage extends StatefulWidget {
  final Function(InvestmentHistory) onCalculationComplete;

  const HomePage({
    super.key,
    required this.onCalculationComplete,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // ==========================================================
  // FORM KEY
  // ==========================================================
  final _formKey = GlobalKey<FormState>();

  // ==========================================================
  // CONTROLLER INPUT
  // ==========================================================
  final _initialController = TextEditingController();
  final _monthlyController = TextEditingController();
  final _rateController = TextEditingController();
  final _durationController = TextEditingController();

  // ==========================================================
  // HASIL PERHITUNGAN
  // ==========================================================
  double? _finalBalance;
  double? _totalPrincipal;
  double? _totalInterest;

  @override
  void dispose() {
    _initialController.dispose();
    _monthlyController.dispose();
    _rateController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  // ==========================================================
  // FORMAT RUPIAH
  // ==========================================================
  String _formatRupiah(double value) {
    final rounded = value.round().toString();

    final chars = rounded.split('').reversed.toList();
    final groups = <String>[];

    for (var i = 0; i < chars.length; i += 3) {
      groups.add(
        chars.skip(i).take(3).toList().reversed.join(),
      );
    }

    return 'Rp ${groups.reversed.join('.')}';
  }

  // ==========================================================
  // KONVERSI TEXT KE ANGKA
  // ==========================================================
  double _parse(String value) {
    return double.parse(
      value.trim().replaceAll(',', '.'),
    );
  }

  // ==========================================================
  // VALIDASI INPUT
  // ==========================================================
  String? _validateNumber(
    String? value, {
    bool allowZero = true,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'Field ini wajib diisi';
    }

    final number = double.tryParse(
      value.trim().replaceAll(',', '.'),
    );

    if (number == null) {
      return 'Masukkan angka yang valid';
    }

    if (number < 0) {
      return 'Nilai tidak boleh negatif';
    }

    if (!allowZero && number <= 0) {
      return 'Nilai harus lebih dari 0';
    }

    return null;
  }

  // ==========================================================
  // FUNGSI HITUNG
  // ==========================================================
  void _calculate() {
    FocusScope.of(context).unfocus();

    // Mengecek semua input.
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Periksa kembali data yang kamu masukkan.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      return;
    }

    // Mengambil data input.
    final initial = _parse(_initialController.text);
    final monthly = _parse(_monthlyController.text);
    final annualRate = _parse(_rateController.text) / 100;
    final years = _parse(_durationController.text);

    // Mengubah tahun menjadi bulan.
    final months = (years * 12).round();

    // Mengubah bunga tahunan menjadi bunga bulanan.
    final monthlyRate = annualRate / 12;

    // Saldo awal.
    var balance = initial;

    // ========================================================
    // PERHITUNGAN BUNGA MAJEMUK
    // ========================================================
    for (var month = 0; month < months; month++) {
      balance =
          balance * (1 + monthlyRate) + monthly;
    }

    // Total modal yang disetor.
    final principal =
        initial + (monthly * months);

    // Total keuntungan/bunga.
    final interest = balance - principal;

    // Memperbarui hasil di halaman.
    setState(() {
      _finalBalance = balance;
      _totalPrincipal = principal;
      _totalInterest = interest;
    });

    // ========================================================
    // SIMPAN KE RIWAYAT
    // ========================================================
    widget.onCalculationComplete(
      InvestmentHistory(
        initial: initial,
        monthly: monthly,
        rate: _parse(_rateController.text),
        duration: years,
        finalBalance: balance,
        totalPrincipal: principal,
        totalInterest: interest,
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Perhitungan berhasil disimpan ke Riwayat.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================================
  // FUNGSI RESET
  // ==========================================================
  void _reset() {
    _initialController.clear();
    _monthlyController.clear();
    _rateController.clear();
    _durationController.clear();

    setState(() {
      _finalBalance = null;
      _totalPrincipal = null;
      _totalInterest = null;
    });
  }

  // ==========================================================
  // INPUT FIELD
  // ==========================================================
  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? prefixText,
    String? suffixText,
    required String? Function(String?) validator,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      child: TextFormField(
        controller: controller,

        keyboardType:
            const TextInputType.numberWithOptions(
          decimal: true,
        ),

        validator: validator,

        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon),
          prefixText: prefixText,
          suffixText: suffixText,

          filled: true,
          fillColor: Colors.white,

          contentPadding:
              const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 17,
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: Color(0xFFE3EAE5),
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: Color(0xFF009B63),
              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // CARD HASIL
  // ==========================================================
  Widget _buildResultCard() {
    if (_finalBalance == null) {
      return Container(
        padding: const EdgeInsets.all(22),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),

          boxShadow: const [
            BoxShadow(
              blurRadius: 18,
              offset: Offset(0, 8),
              color: Color(0x12000000),
            ),
          ],
        ),

        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,

              decoration: const BoxDecoration(
                color: Color(0xFFE1F6EB),
                shape: BoxShape.circle,
              ),

              child: const Icon(
                Icons.account_balance_wallet_outlined,
                color: Color(0xFF009B63),
                size: 29,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'ESTIMASI SALDO AKHIR',
              style: TextStyle(
                fontSize: 12,
                color: Colors.black54,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),

            const SizedBox(height: 7),

            const Text(
              'Belum dihitung',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Isi data investasi lalu tekan Hitung',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black45,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    final profitPercentage =
        _totalPrincipal! > 0
            ? (_totalInterest! / _totalPrincipal!) * 100
            : 0;

    return Container(
      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),

        boxShadow: const [
          BoxShadow(
            blurRadius: 18,
            offset: Offset(0, 8),
            color: Color(0x12000000),
          ),
        ],
      ),

      child: Column(
        children: [
          const Text(
            'ESTIMASI SALDO AKHIR',
            style: TextStyle(
              fontSize: 12,
              color: Colors.black54,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),

          const SizedBox(height: 7),

          FittedBox(
            child: Text(
              _formatRupiah(_finalBalance!),
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: Color(0xFF006B45),
              ),
            ),
          ),

          const SizedBox(height: 16),

          const Divider(),

          const SizedBox(height: 5),

          Row(
            children: [
              const Icon(
                Icons.trending_up_rounded,
                color: Color(0xFF009B63),
              ),

              const SizedBox(width: 8),

              const Expanded(
                child: Text(
                  'Estimasi Keuntungan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              Text(
                _formatRupiah(_totalInterest!),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF007A4D),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${profitPercentage.toStringAsFixed(2)}% dari total modal',
              style: const TextStyle(
                color: Colors.black45,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // BUILD BERANDA
  // ==========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F6),

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,

        titleSpacing: 20,

        title: const Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            Text(
              'INVESTMATE',
              style: TextStyle(
                color: Color(0xFF009B63),
                fontWeight: FontWeight.w900,
                fontSize: 21,
                letterSpacing: 1,
              ),
            ),

            Text(
              'Smart Investment Calculator',
              style: TextStyle(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context)
                  .showSnackBar(
                const SnackBar(
                  content: Text(
                    'Selamat datang di InvestMate!',
                  ),
                  behavior:
                      SnackBarBehavior.floating,
                ),
              );
            },

            icon: const Icon(
              Icons.notifications_none_rounded,
            ),
          ),

          const SizedBox(width: 8),
        ],
      ),

      // ========================================================
      // BODY BERANDA
      // ========================================================
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            20,
            18,
            20,
            30,
          ),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,

              children: [
                // =================================================
                // HEADER
                // =================================================
                Container(
                  padding: const EdgeInsets.all(22),

                  decoration: BoxDecoration(
                    color: const Color(0xFF009B63),
                    borderRadius:
                        BorderRadius.circular(26),
                  ),

                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [
                            Text(
                              'Halo, Investor! 👋',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            SizedBox(height: 8),

                            Text(
                              'Rencanakan investasimu,\n'
                              'capai tujuan finansialmu.',
                              style: TextStyle(
                                color: Colors.white,
                                height: 1.45,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Container(
                        width: 68,
                        height: 68,

                        decoration:
                            BoxDecoration(
                          color: Colors.white
                              .withOpacity(0.18),
                          shape: BoxShape.circle,
                        ),

                        child: const Icon(
                          Icons.auto_graph_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // =================================================
                // CARD ESTIMASI
                // =================================================
                _buildResultCard(),

                const SizedBox(height: 22),

                // =================================================
                // JUDUL SIMULASI
                // =================================================
                const Row(
                  children: [
                    Icon(
                      Icons.calculate_outlined,
                      color: Color(0xFF009B63),
                    ),

                    SizedBox(width: 8),

                    Text(
                      'SIMULASI INVESTASI',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 13),

                // =================================================
                // INPUT SALDO AWAL
                // =================================================
                _inputField(
                  controller:
                      _initialController,

                  label: 'Saldo Awal',

                  hint: 'Contoh: 1000000',

                  icon: Icons
                      .account_balance_wallet_outlined,

                  prefixText: 'Rp ',

                  validator: (value) =>
                      _validateNumber(value),
                ),

                // =================================================
                // INPUT SETORAN BULANAN
                // =================================================
                _inputField(
                  controller:
                      _monthlyController,

                  label: 'Setoran Bulanan',

                  hint: 'Contoh: 500000',

                  icon:
                      Icons.savings_outlined,

                  prefixText: 'Rp ',

                  validator: (value) =>
                      _validateNumber(value),
                ),

                // =================================================
                // INPUT BUNGA
                // =================================================
                _inputField(
                  controller:
                      _rateController,

                  label: 'Bunga per Tahun',

                  hint: 'Contoh: 6',

                  icon:
                      Icons.percent_rounded,

                  suffixText: '%',

                  validator: (value) =>
                      _validateNumber(value),
                ),

                // =================================================
                // INPUT DURASI
                // =================================================
                _inputField(
                  controller:
                      _durationController,

                  label: 'Durasi Investasi',

                  hint: 'Contoh: 5',

                  icon: Icons
                      .calendar_month_outlined,

                  suffixText: 'Tahun',

                  validator: (value) =>
                      _validateNumber(
                    value,
                    allowZero: false,
                  ),
                ),

                const SizedBox(height: 6),

                // =================================================
                // TOMBOL HITUNG
                // =================================================
                SizedBox(
                  height: 55,

                  child: FilledButton.icon(
                    onPressed: _calculate,

                    icon: const Icon(
                      Icons.calculate_rounded,
                    ),

                    label: const Text(
                      'HITUNG',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight:
                            FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),

                    style:
                        FilledButton.styleFrom(
                      backgroundColor:
                          const Color(0xFF009B63),

                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          16,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // =================================================
                // TOMBOL RESET
                // =================================================
                SizedBox(
                  height: 52,

                  child: OutlinedButton.icon(
                    onPressed: _reset,

                    icon: const Icon(
                      Icons.refresh_rounded,
                    ),

                    label: const Text(
                      'RESET',
                      style: TextStyle(
                        fontWeight:
                            FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),

                    style:
                        OutlinedButton.styleFrom(
                      foregroundColor:
                          const Color(0xFF009B63),

                      side: const BorderSide(
                        color: Color(0xFF009B63),
                      ),

                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          16,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // =================================================
                // CATATAN
                // =================================================
                Container(
                  padding:
                      const EdgeInsets.all(15),

                  decoration: BoxDecoration(
                    color:
                        const Color(0xFFEAF7EF),

                    borderRadius:
                        BorderRadius.circular(16),
                  ),

                  child: const Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Icon(
                        Icons
                            .lightbulb_outline_rounded,
                        color:
                            Color(0xFF009B63),
                      ),

                      SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          'Catatan: simulasi menggunakan '
                          'perhitungan bunga majemuk bulanan '
                          'dan hasil merupakan estimasi.',

                          style: TextStyle(
                            fontSize: 12,
                            height: 1.45,
                            color:
                                Color(0xFF31503F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// HALAMAN RIWAYAT
// ============================================================
// Menampilkan semua hasil perhitungan yang sudah dilakukan.
class HistoryPage extends StatelessWidget {
  final List<InvestmentHistory> history;
  final VoidCallback onClearHistory;

  const HistoryPage({
    super.key,
    required this.history,
    required this.onClearHistory,
  });

  // ==========================================================
  // FORMAT RUPIAH
  // ==========================================================
  String _formatRupiah(double value) {
    final rounded = value.round().toString();

    final chars = rounded.split('').reversed.toList();
    final groups = <String>[];

    for (var i = 0; i < chars.length; i += 3) {
      groups.add(
        chars.skip(i).take(3).toList().reversed.join(),
      );
    }

    return 'Rp ${groups.reversed.join('.')}';
  }

  // ==========================================================
  // KONFIRMASI HAPUS
  // ==========================================================
  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Hapus Riwayat?',
          ),

          content: const Text(
            'Semua riwayat perhitungan akan dihapus.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text('Batal'),
            ),

            FilledButton(
              onPressed: () {
                onClearHistory();
                Navigator.pop(context);
              },

              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF5F8F6),

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,

        title: const Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            Text(
              'RIWAYAT',
              style: TextStyle(
                color: Color(0xFF009B63),
                fontWeight: FontWeight.w900,
                fontSize: 21,
              ),
            ),

            Text(
              'Perhitungan investasi kamu',
              style: TextStyle(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),
          ],
        ),

        actions: [
          if (history.isNotEmpty)
            IconButton(
              onPressed: () {
                _confirmClear(context);
              },

              icon: const Icon(
                Icons.delete_outline_rounded,
              ),
            ),

          const SizedBox(width: 8),
        ],
      ),

      body: history.isEmpty
          ? _buildEmptyHistory()
          : ListView.builder(
              padding: const EdgeInsets.all(20),

              itemCount: history.length,

              itemBuilder: (context, index) {
                final item = history[index];

                return _buildHistoryCard(
                  context,
                  item,
                  index,
                );
              },
            ),
    );
  }

  // ==========================================================
  // TAMPILAN RIWAYAT KOSONG
  // ==========================================================
  Widget _buildEmptyHistory() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [
            Container(
              width: 80,
              height: 80,

              decoration: const BoxDecoration(
                color: Color(0xFFE1F6EB),
                shape: BoxShape.circle,
              ),

              child: const Icon(
                Icons.history_rounded,
                color: Color(0xFF009B63),
                size: 40,
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'Belum Ada Riwayat',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Hasil perhitungan investasi kamu '
              'akan muncul di sini.',
              textAlign: TextAlign.center,

              style: TextStyle(
                color: Colors.black54,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // CARD RIWAYAT
  // ==========================================================
  Widget _buildHistoryCard(
    BuildContext context,
    InvestmentHistory item,
    int index,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(22),

        boxShadow: const [
          BoxShadow(
            blurRadius: 14,
            offset: Offset(0, 6),
            color: Color(0x0D000000),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          // Header card.
          Row(
            children: [
              Container(
                width: 44,
                height: 44,

                decoration:
                    const BoxDecoration(
                  color: Color(0xFFE1F6EB),
                  shape: BoxShape.circle,
                ),

                child: const Icon(
                  Icons.trending_up_rounded,
                  color: Color(0xFF009B63),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      'Investasi ${item.duration.toStringAsFixed(0)} Tahun',
                      style: const TextStyle(
                        fontWeight:
                            FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      'Riwayat #${index + 1}',
                      style: const TextStyle(
                        color: Colors.black45,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          const Divider(),

          // Saldo awal.
          _historyRow(
            'Saldo Awal',
            _formatRupiah(item.initial),
          ),

          // Setoran.
          _historyRow(
            'Setoran Bulanan',
            _formatRupiah(item.monthly),
          ),

          // Bunga.
          _historyRow(
            'Bunga per Tahun',
            '${item.rate.toStringAsFixed(2)}%',
          ),

          const SizedBox(height: 5),

          const Divider(),

          const SizedBox(height: 5),

          // Saldo akhir.
          _historyRow(
            'Saldo Akhir',
            _formatRupiah(item.finalBalance),
            highlighted: true,
          ),

          // Total bunga.
          _historyRow(
            'Total Bunga',
            _formatRupiah(item.totalInterest),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // BARIS RIWAYAT
  // ==========================================================
  Widget _historyRow(
    String title,
    String value, {
    bool highlighted = false,
  }) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 6,
      ),

      child: Row(
        children: [
          Expanded(
            child: Text(
              title,

              style: TextStyle(
                fontSize:
                    highlighted ? 14 : 12,

                color: highlighted
                    ? const Color(0xFF007A4D)
                    : Colors.black54,

                fontWeight: highlighted
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
          ),

          Flexible(
            child: Text(
              value,

              textAlign: TextAlign.end,

              style: TextStyle(
                fontSize:
                    highlighted ? 16 : 13,

                fontWeight:
                    FontWeight.bold,

                color: highlighted
                    ? const Color(0xFF007A4D)
                    : const Color(0xFF26332D),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// HALAMAN TENTANG
// ============================================================
// Berisi informasi mengenai aplikasi InvestMate.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF5F8F6),

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,

        title: const Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            Text(
              'TENTANG',
              style: TextStyle(
                color: Color(0xFF009B63),
                fontWeight: FontWeight.w900,
                fontSize: 21,
              ),
            ),

            Text(
              'Informasi aplikasi',
              style: TextStyle(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            // ===================================================
            // LOGO INVESTMATE
            // ===================================================
            Container(
              width: double.infinity,

              padding:
                  const EdgeInsets.all(28),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(26),

                boxShadow: const [
                  BoxShadow(
                    blurRadius: 16,
                    offset: Offset(0, 7),
                    color: Color(0x10000000),
                  ),
                ],
              ),

              child: Column(
                children: [
                  Container(
                    width: 85,
                    height: 85,

                    decoration:
                        const BoxDecoration(
                      color: Color(0xFFE1F6EB),
                      shape: BoxShape.circle,
                    ),

                    child: const Icon(
                      Icons.auto_graph_rounded,
                      color: Color(0xFF009B63),
                      size: 45,
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'INVESTMATE',
                    style: TextStyle(
                      color: Color(0xFF009B63),
                      fontSize: 26,
                      fontWeight:
                          FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Smart Investment Calculator',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ===================================================
            // DESKRIPSI
            // ===================================================
            _aboutCard(
              icon: Icons.info_outline_rounded,
              title: 'Tentang Aplikasi',
              child: const Text(
                'InvestMate adalah aplikasi simulasi '
                'investasi sederhana yang membantu pengguna '
                'memperkirakan saldo akhir berdasarkan saldo '
                'awal, setoran bulanan, bunga per tahun, '
                'dan durasi investasi.',
                style: TextStyle(
                  height: 1.55,
                  color: Colors.black54,
                  fontSize: 13,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ===================================================
            // FITUR
            // ===================================================
            _aboutCard(
              icon: Icons.stars_outlined,
              title: 'Fitur Aplikasi',

              child: const Column(
                children: [
                  _FeatureItem(
                    icon: Icons.calculate_outlined,
                    text: 'Simulasi bunga majemuk',
                  ),

                  _FeatureItem(
                    icon: Icons.account_balance_wallet_outlined,
                    text: 'Perhitungan saldo akhir',
                  ),

                  _FeatureItem(
                    icon: Icons.history_rounded,
                    text: 'Riwayat perhitungan',
                  ),

                  _FeatureItem(
                    icon: Icons.verified_outlined,
                    text: 'Validasi input',
                  ),

                  _FeatureItem(
                    icon: Icons.phone_android_rounded,
                    text: 'Tampilan responsif',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ===================================================
            // CARA KERJA
            // ===================================================
            _aboutCard(
              icon: Icons.functions_rounded,
              title: 'Cara Perhitungan',

              child: const Text(
                'Aplikasi menggunakan simulasi bunga majemuk '
                'bulanan. Saldo dihitung setiap bulan berdasarkan '
                'saldo sebelumnya, bunga bulanan, dan setoran '
                'bulanan.',
                style: TextStyle(
                  height: 1.55,
                  color: Colors.black54,
                  fontSize: 13,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ===================================================
            // VERSI
            // ===================================================
            Container(
              width: double.infinity,

              padding:
                  const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: const Color(0xFFEAF7EF),
                borderRadius:
                    BorderRadius.circular(18),
              ),

              child: const Column(
                children: [
                  Text(
                    'InvestMate',
                    style: TextStyle(
                      fontWeight:
                          FontWeight.bold,
                      color: Color(0xFF007A4D),
                    ),
                  ),

                  SizedBox(height: 5),

                  Text(
                    'Versi 1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),

                  SizedBox(height: 4),

                  Text(
                    'UI/UX Layouting & State Management',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.black45,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // CARD TENTANG
  // ==========================================================
  Widget _aboutCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(20),

        boxShadow: const [
          BoxShadow(
            blurRadius: 12,
            offset: Offset(0, 5),
            color: Color(0x0D000000),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(
                icon,
                color: const Color(0xFF009B63),
              ),

              const SizedBox(width: 9),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          child,
        ],
      ),
    );
  }
}

// ============================================================
// ITEM FITUR
// ============================================================
class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureItem({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 7,
      ),

      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,

            decoration:
                const BoxDecoration(
              color: Color(0xFFEAF7EF),
              shape: BoxShape.circle,
            ),

            child: Icon(
              icon,
              size: 17,
              color: Color(0xFF009B63),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}