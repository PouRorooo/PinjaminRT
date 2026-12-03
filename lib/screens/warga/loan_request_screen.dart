import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import 'loan_success_screen.dart';

class LoanRequestScreen extends StatefulWidget {
  final String itemId;

  const LoanRequestScreen({super.key, required this.itemId});

  @override
  State<LoanRequestScreen> createState() => _LoanRequestScreenState();
}

class _LoanRequestScreenState extends State<LoanRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _keperluanController = TextEditingController();
  final _catatanController = TextEditingController();

  DateTime _focusedDay = DateTime.now();
  DateTime? _rangeStart = DateTime.now();
  DateTime? _rangeEnd = DateTime.now().add(const Duration(days: 1));
  int _jumlah = 1;

  @override
  void dispose() {
    _keperluanController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final item = state.getItemById(widget.itemId);
    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pengajuan Pinjaman')),
        body: const Center(child: Text('Barang tidak ditemukan.')),
      );
    }

    final start = _rangeStart ?? DateTime.now();
    final end = _rangeEnd ?? start;
    final availableForDates =
        state.availableStockForRange(item.id, start, end);
    final maxAllowed = availableForDates < item.maxPerLoan
        ? availableForDates
        : item.maxPerLoan;
    final hasConflict = availableForDates < _jumlah;

    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Peminjaman')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Item Header
            Card(
              child: ListTile(
                title: Text(
                  item.nama,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'Maks. ${item.maxPerLoan} unit • Lokasi: ${item.lokasi}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Kalender Booking
            const Text(
              'Pilih Tanggal Pinjam & Kembali',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: TableCalendar(
                  firstDay: DateTime.now().subtract(const Duration(days: 1)),
                  lastDay: DateTime.now().add(const Duration(days: 90)),
                  focusedDay: _focusedDay,
                  rangeStartDay: _rangeStart,
                  rangeEndDay: _rangeEnd,
                  rangeSelectionMode: RangeSelectionMode.toggledOn,
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                  ),
                  calendarStyle: CalendarStyle(
                    rangeHighlightColor: AppColors.primarySoft,
                    rangeStartDecoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    rangeEndDecoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.25),
                      shape: BoxShape.circle,
                    ),
                  ),
                  onRangeSelected: (s, e, focusedDay) {
                    setState(() {
                      _focusedDay = focusedDay;
                      _rangeStart = s;
                      _rangeEnd = e ?? s;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Info rentang tanggal & deteksi bentrok
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: hasConflict ? AppColors.dangerBg : AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    hasConflict
                        ? Icons.warning_amber_rounded
                        : Icons.event_available_rounded,
                    color:
                        hasConflict ? AppColors.dangerText : AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      hasConflict
                          ? 'Jadwal bentrok! Tersedia $availableForDates unit pada ${DateFormat('dd MMM').format(start)} - ${DateFormat('dd MMM').format(end)}.'
                          : 'Tersedia $availableForDates unit untuk ${DateFormat('dd MMM').format(start)} - ${DateFormat('dd MMM').format(end)}.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: hasConflict
                            ? AppColors.dangerText
                            : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Jumlah Pinjam
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jumlah Unit',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                Row(
                  children: [
                    IconButton.outlined(
                      onPressed: _jumlah > 1
                          ? () => setState(() => _jumlah--)
                          : null,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        '$_jumlah',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton.outlined(
                      onPressed: _jumlah < maxAllowed
                          ? () => setState(() => _jumlah++)
                          : null,
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _keperluanController,
              decoration: const InputDecoration(
                labelText: 'Keperluan Acara',
                hintText: 'Contoh: Pengajian RT / Kerja Bakti / Hajatan',
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Keperluan wajib diisi'
                  : null,
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _catatanController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan Tambahan (Opsional)',
                hintText: 'Contoh: Diambil pukul 16.00 WIB',
              ),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: (hasConflict || maxAllowed <= 0)
                  ? null
                  : () async {
                      if (!_formKey.currentState!.validate()) return;
                      final loan = await state.submitLoan(
                        item: item,
                        jumlah: _jumlah,
                        tglMulai: start,
                        tglSelesai: end,
                        keperluan: _keperluanController.text,
                        catatan: _catatanController.text,
                      );
                      if (!mounted || loan == null) return;
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LoanSuccessScreen(loan: loan),
                        ),
                      );
                    },
              child: const Text('Kirim Pengajuan'),
            ),
          ],
        ),
      ),
    );
  }
}
