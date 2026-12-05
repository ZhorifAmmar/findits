import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../providers/item_provider.dart';

// ===== screens/report_form_screen.dart =====
// Form tambah dan ubah laporan. Isi field adalah ephemeral state (cukup di
// widget ini, pakai setState). Data baru dikirim ke ItemProvider (app state)
// saat tombol Simpan ditekan, lalu layar ditutup dengan Navigator.pop.
class ReportFormScreen extends StatefulWidget {
  final Item? item; // null = laporan baru, terisi = mode ubah

  const ReportFormScreen({super.key, this.item});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judul;
  late final TextEditingController _deskripsi;
  late final TextEditingController _lokasi;

  late ItemType _tipe;
  int? _categoryId;
  String? _dropPointId;
  late DateTime _waktu;
  Uint8List? _foto;
  String _fotoExt = 'jpg';

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    final it = widget.item;
    _judul = TextEditingController(text: it?.judul ?? '');
    _deskripsi = TextEditingController(text: it?.deskripsi ?? '');
    _lokasi = TextEditingController(text: it?.lokasi ?? '');
    _tipe = it?.tipe ?? ItemType.hilang;
    _categoryId = it?.categoryId;
    _dropPointId = it?.dropPointId;
    _waktu = it?.waktu ?? DateTime.now();
    // Kategori dan drop point diambil dari Supabase untuk dropdown.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<ItemProvider>().loadOptions(),
    );
  }

  @override
  void dispose() {
    _judul.dispose();
    _deskripsi.dispose();
    _lokasi.dispose();
    super.dispose();
  }

  Future<void> _pilihFoto(ImageSource source) async {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1280,
      imageQuality: 75,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _foto = bytes;
      _fotoExt = file.name.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
    });
  }

  Future<void> _pilihWaktu() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _waktu,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
    );
    if (tanggal == null || !mounted) return;
    final jam = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_waktu),
    );
    setState(() {
      _waktu = DateTime(tanggal.year, tanggal.month, tanggal.day,
          jam?.hour ?? _waktu.hour, jam?.minute ?? _waktu.minute);
    });
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<ItemProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final input = ItemInput(
      tipe: _tipe,
      judul: _judul.text.trim(),
      deskripsi: _deskripsi.text.trim(),
      categoryId: _categoryId!,
      lokasi: _lokasi.text.trim(),
      waktu: _waktu,
      dropPointId: _dropPointId,
      fotoBytes: _foto,
      fotoExt: _fotoExt,
    );

    final hasil = _isEdit
        ? await provider.updateItem(widget.item!, input)
        : await provider.addItem(input);

    if (hasil == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? 'Gagal menyimpan')),
      );
      return;
    }
    messenger.showSnackBar(SnackBar(
      content: Text(_isEdit ? 'Laporan diperbarui' : 'Laporan berhasil dibuat'),
    ));
    // Kembalikan item hasil simpan ke layar sebelumnya.
    navigator.pop(hasil);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final provider = context.watch<ItemProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Laporan' : 'Buat Laporan')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Jenis laporan', style: tt.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<ItemType>(
                segments: const [
                  ButtonSegment(
                    value: ItemType.hilang,
                    label: Text('Barang hilang'),
                    icon: Icon(Icons.search_off),
                  ),
                  ButtonSegment(
                    value: ItemType.temuan,
                    label: Text('Barang temuan'),
                    icon: Icon(Icons.inventory_2_outlined),
                  ),
                ],
                selected: {_tipe},
                onSelectionChanged: (s) => setState(() => _tipe = s.first),
              ),
              const SizedBox(height: 16),
              _FotoPicker(
                bytes: _foto,
                url: widget.item?.fotoUrl,
                onPick: _pilihFoto,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _judul,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nama barang',
                  hintText: 'Contoh: Dompet kulit hitam',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nama barang wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _categoryId,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: provider.categories
                    .map((c) => DropdownMenuItem(value: c.id, child: Text(c.nama)))
                    .toList(),
                onChanged: (v) => setState(() => _categoryId = v),
                validator: (v) => v == null ? 'Pilih kategori' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _deskripsi,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  hintText: 'Ciri-ciri barang, warna, isi, dan sebagainya',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (v) =>
                    (v == null || v.trim().length < 10) ? 'Minimal 10 karakter' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lokasi,
                decoration: InputDecoration(
                  labelText: _tipe == ItemType.hilang
                      ? 'Lokasi terakhir terlihat'
                      : 'Lokasi ditemukan',
                  prefixIcon: const Icon(Icons.place_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Lokasi wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.schedule),
                title: const Text('Waktu kejadian'),
                subtitle: Text(formatWaktu(_waktu)),
                trailing: TextButton(onPressed: _pilihWaktu, child: const Text('Ubah')),
              ),
              if (_tipe == ItemType.temuan) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _dropPointId,
                  decoration: const InputDecoration(
                    labelText: 'Dititipkan di drop point (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  items: provider.dropPoints
                      .map((d) => DropdownMenuItem(value: d.id, child: Text(d.nama)))
                      .toList(),
                  onChanged: (v) => setState(() => _dropPointId = v),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: provider.isLoading ? null : _simpan,
                  icon: provider.isLoading
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: cs.onPrimary),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_isEdit ? 'Simpan perubahan' : 'Kirim laporan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FotoPicker extends StatelessWidget {
  final Uint8List? bytes;
  final String? url;
  final void Function(ImageSource) onPick;

  const _FotoPicker({required this.bytes, required this.url, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget isi;
    if (bytes != null) {
      isi = Image.memory(bytes!, fit: BoxFit.cover);
    } else if (url != null) {
      isi = Image.network(url!, fit: BoxFit.cover);
    } else {
      isi = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_a_photo_outlined, size: 40, color: cs.onSurfaceVariant),
          const SizedBox(height: 8),
          Text('Tambah foto barang',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: cs.onSurfaceVariant)),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 180,
            color: cs.surfaceContainerHighest,
            child: isi,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => onPick(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Kamera'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => onPick(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Galeri'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
