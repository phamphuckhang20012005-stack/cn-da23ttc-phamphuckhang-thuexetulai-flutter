import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../loi/hang_so/hang_so_ung_dung.dart';
import '../../../loi/giao_dien/giao_dien_ung_dung.dart';
import '../../../loi/tien_ich/tien_ich_ung_dung.dart';
import '../../../du_lieu/mo_hinh/phuong_tien_model.dart';
import '../../../du_lieu/dich_vu/dich_vu_cloudinary.dart';

class ManHinhFormXeQuanTri extends StatefulWidget {
  final PhuongTienModel? existing;

  const ManHinhFormXeQuanTri({super.key, this.existing});

  @override
  State<ManHinhFormXeQuanTri> createState() => _AdminVehicleFormScreenState();
}

class _AdminVehicleFormScreenState extends State<ManHinhFormXeQuanTri> {
  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _seatsCtrl = TextEditingController();
  final _transmissionCtrl = TextEditingController();
  final _fuelCtrl = TextEditingController();
  final _consumptionCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _customAmenityCtrl = TextEditingController();
  final _customRuleCtrl = TextEditingController();

  int _step = 0;
  late List<String> _amenities;
  late List<String> _rules;
  bool _visibleForRent = true;
  String _status = TrangThaiXe.sanSang;
  List<String> _existingUrls = [];
  final List<XFile> _pickedFiles = [];
  final List<Uint8List> _pickedBytes = [];
  String _registrationDocUrl = '';
  String _inspectionDocUrl = '';
  String _insuranceDocUrl = '';
  XFile? _registrationDocFile;
  XFile? _inspectionDocFile;
  XFile? _insuranceDocFile;
  Uint8List? _registrationDocBytes;
  Uint8List? _inspectionDocBytes;
  Uint8List? _insuranceDocBytes;
  bool _saving = false;

  static const List<String> _stepLabels = [
    '1. Cơ bản',
    '2. Giá & Vị trí',
    '3. Giấy tờ & Ảnh',
  ];

  static const List<String> _brandSuggestions = [
    'Toyota',
    'VinFast',
    'Hyundai',
    'Mitsubishi',
    'Kia',
    'Honda',
    'Mazda',
    'Ford',
  ];

  static const List<String> _consumptionPresets = [
    '5.2L/100km',
    '5.8L/100km',
    '6.5L/100km',
    '7.4L/100km',
    '326 km/lần sạc',
  ];

  static const List<int> _pricePresets = [
    600000,
    750000,
    950000,
    1050000,
    1200000,
    1500000,
  ];

  bool get _isEdit => widget.existing != null;
  int get _totalImages => _existingUrls.length + _pickedBytes.length;
  int get _uploadedLegalDocCount {
    int count = 0;
    if (_registrationDocBytes != null || _registrationDocUrl.isNotEmpty) {
      count++;
    }
    if (_inspectionDocBytes != null || _inspectionDocUrl.isNotEmpty) count++;
    if (_insuranceDocBytes != null || _insuranceDocUrl.isNotEmpty) count++;
    return count;
  }

  @override
  void initState() {
    super.initState();
    final v = widget.existing;
    if (v != null) {
      _nameCtrl.text = v.name;
      _brandCtrl.text = v.brand;
      _plateCtrl.text = v.bienSo;
      _seatsCtrl.text = '${v.seats}';
      _transmissionCtrl.text = v.hopSo;
      _fuelCtrl.text = v.loaiNhienLieu;
      _consumptionCtrl.text = v.mucTieuThu;
      _priceCtrl.text = '${v.giaThueNgay}';
      _addressCtrl.text = v.address;
      _latCtrl.text = '${v.lat}';
      _lngCtrl.text = '${v.lng}';
      _descCtrl.text = v.description;
      _amenities = [...v.amenities];
      _rules = [...v.rules];
      _visibleForRent = v.hienThiChoThue;
      _status = v.status;
      _existingUrls = [...v.imageUrls];
      _registrationDocUrl = v.anhCaVet;
      _inspectionDocUrl = v.anhDangKiem;
      _insuranceDocUrl = v.anhBaoHiem;
    } else {
      _brandCtrl.text = 'Toyota';
      _plateCtrl.text = '64A-128.45';
      _seatsCtrl.text = '5';
      _transmissionCtrl.text = 'Số tự động';
      _fuelCtrl.text = 'Xăng';
      _consumptionCtrl.text = '5.8L/100km';
      _priceCtrl.text = '750000';
      _addressCtrl.text = 'Số 73 Nguyễn Huệ, P.2, TP. Vĩnh Long';
      _latCtrl.text = '${HangSoUngDung.defaultLat}';
      _lngCtrl.text = '${HangSoUngDung.defaultLng}';
      _descCtrl.text =
          'Xe sạch sẽ, bảo dưỡng định kỳ, giao nhận đúng giờ tại TP. Vĩnh Long.';
      _amenities = [...PhuongTienModel.tienNghiMacDinh];
      _rules = [...PhuongTienModel.quyDinhMacDinh];
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _plateCtrl.dispose();
    _seatsCtrl.dispose();
    _transmissionCtrl.dispose();
    _fuelCtrl.dispose();
    _consumptionCtrl.dispose();
    _priceCtrl.dispose();
    _addressCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _descCtrl.dispose();
    _customAmenityCtrl.dispose();
    _customRuleCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final files = await ImagePicker().pickMultiImage(imageQuality: 75);
    if (files.isEmpty) return;
    final bytesList = <Uint8List>[];
    for (final f in files) {
      bytesList.add(await f.readAsBytes());
    }
    if (mounted) {
      setState(() {
        _pickedFiles.addAll(files);
        _pickedBytes.addAll(bytesList);
      });
    }
  }

  Future<void> _pickLegalDoc(
    void Function(XFile file, Uint8List bytes) onPicked,
  ) async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) {
      setState(() => onPicked(file, bytes));
    }
  }

  void _showDocZoomDialog({
    required String title,
    Uint8List? bytes,
    String? url,
  }) {
    if (bytes == null && (url == null || url.isEmpty)) return;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            const Divider(),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 420),
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: bytes != null
                    ? Image.memory(bytes, fit: BoxFit.contain)
                    : Image.network(url!, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUploadedDocActions({
    required String title,
    Uint8List? bytes,
    required String existingUrl,
    required VoidCallback onReplace,
    required VoidCallback onRemove,
  }) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: MauSacUngDung.textPrimary,
                ),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.visibility_outlined,
                color: MauSacUngDung.primary,
              ),
              title: const Text('Xem ảnh giấy tờ'),
              onTap: () {
                Navigator.pop(ctx);
                _showDocZoomDialog(
                  title: title,
                  bytes: bytes,
                  url: existingUrl,
                );
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.upload_file_outlined,
                color: MauSacUngDung.primary,
              ),
              title: const Text('Thay ảnh mới'),
              onTap: () {
                Navigator.pop(ctx);
                onReplace();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline_rounded,
                color: MauSacUngDung.error,
              ),
              title: const Text(
                'Xóa ảnh này',
                style: TextStyle(color: MauSacUngDung.error),
              ),
              onTap: () {
                Navigator.pop(ctx);
                onRemove();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  bool _validateStep0() {
    if (_brandCtrl.text.trim().isEmpty ||
        _nameCtrl.text.trim().isEmpty ||
        _plateCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập đầy đủ Hãng xe, Tên dòng xe và Biển số.'),
        ),
      );
      return false;
    }
    return true;
  }

  void _nextStep() {
    if (_step == 0 && !_validateStep0()) return;
    if (_step < 2) {
      setState(() => _step++);
    }
  }

  Future<void> _save() async {
    if (!_validateStep0()) {
      setState(() => _step = 0);
      return;
    }
    if (_existingUrls.isEmpty && _pickedBytes.isEmpty) {
      setState(() => _step = 2);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng thêm ít nhất 1 ảnh xe.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final urls = [..._existingUrls];
      for (int i = 0; i < _pickedBytes.length; i++) {
        final u = await DichVuCloudinary.taiLenBytes(
          _pickedBytes[i],
          filename: _pickedFiles[i].name,
          folder: 'vehicles',
        );
        if (u != null) urls.add(u);
      }

      if (urls.isEmpty) {
        throw Exception('Không thể tải ảnh xe lên Cloudinary.');
      }

      final regUrl = _registrationDocBytes != null
          ? (await DichVuCloudinary.taiLenBytes(
                _registrationDocBytes!,
                filename: _registrationDocFile?.name ?? 'registration.jpg',
                folder: 'vehicle_docs',
              ) ??
              _registrationDocUrl)
          : _registrationDocUrl;

      final inspUrl = _inspectionDocBytes != null
          ? (await DichVuCloudinary.taiLenBytes(
                _inspectionDocBytes!,
                filename: _inspectionDocFile?.name ?? 'inspection.jpg',
                folder: 'vehicle_docs',
              ) ??
              _inspectionDocUrl)
          : _inspectionDocUrl;

      final insUrl = _insuranceDocBytes != null
          ? (await DichVuCloudinary.taiLenBytes(
                _insuranceDocBytes!,
                filename: _insuranceDocFile?.name ?? 'insurance.jpg',
                folder: 'vehicle_docs',
              ) ??
              _insuranceDocUrl)
          : _insuranceDocUrl;

      final payload = {
        'ten_xe': _nameCtrl.text.trim(),
        'hang_xe': _brandCtrl.text.trim(),
        'bien_so': _plateCtrl.text.trim().toUpperCase(),
        'so_cho': int.tryParse(_seatsCtrl.text.trim()) ?? 5,
        'hop_so': _transmissionCtrl.text.trim().isEmpty
            ? 'Số tự động'
            : _transmissionCtrl.text.trim(),
        'loai_nhien_lieu':
            _fuelCtrl.text.trim().isEmpty ? 'Xăng' : _fuelCtrl.text.trim(),
        'muc_tieu_thu': _consumptionCtrl.text.trim().isEmpty
            ? '6.0L/100km'
            : _consumptionCtrl.text.trim(),
        'gia_thue_ngay': int.tryParse(_priceCtrl.text.trim()) ?? 750000,
        'dia_chi': _addressCtrl.text.trim(),
        'vi_do': double.tryParse(_latCtrl.text.trim()) ?? HangSoUngDung.defaultLat,
        'kinh_do': double.tryParse(_lngCtrl.text.trim()) ?? HangSoUngDung.defaultLng,
        'danh_sach_anh': urls,
        'trang_thai': _status,
        'hien_thi_cho_thue': _visibleForRent,
        'mo_ta': _descCtrl.text.trim(),
        'tien_nghi': _amenities,
        'quy_dinh': _rules,
        'anh_ca_vet': regUrl,
        'anh_dang_kiem': inspUrl,
        'anh_bao_hiem': insUrl,
        if (!_isEdit) ...{
          'diem_danh_gia': 5.0,
          'so_danh_gia': 0,
          'so_chuyen': 0,
        },
      };

      final col =
          FirebaseFirestore.instance.collection(HangSoUngDung.bangPhuongTien);
      if (!_isEdit) {
        await col.add(payload);
      } else {
        await col.doc(widget.existing!.id).update(payload);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: MauSacUngDung.success,
            content: Text(
              _isEdit
                  ? 'Đã cập nhật thông tin xe!'
                  : 'Đã thêm xe mới vào đội xe!',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: MauSacUngDung.error,
            content: Text('Lỗi lưu xe: $e'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openBrandPicker() async {
    final customCtrl = TextEditingController(text: _brandCtrl.text);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              14,
              16,
              MediaQuery.of(ctx).viewInsets.bottom + 18,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Chọn hãng xe',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _brandSuggestions.map((b) {
                    final selected = customCtrl.text.trim() == b;
                    return ChoiceChip(
                      label: Text(b),
                      selected: selected,
                      selectedColor: MauSacUngDung.primaryLight,
                      checkmarkColor: MauSacUngDung.primary,
                      side: BorderSide(
                        color: selected ? MauSacUngDung.primary : MauSacUngDung.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected
                            ? MauSacUngDung.primaryDark
                            : MauSacUngDung.textPrimary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                      onSelected: (_) {
                        setState(() => _brandCtrl.text = b);
                        Navigator.pop(ctx);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: customCtrl,
                  onChanged: (_) => setSt(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Hoặc nhập hãng xe khác',
                    hintText: 'VD: Subaru, Suzuki, MG...',
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    final val = customCtrl.text.trim();
                    if (val.isNotEmpty) {
                      setState(() => _brandCtrl.text = val);
                    }
                    Navigator.pop(ctx);
                  },
                  child: const Text('Áp dụng'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    customCtrl.dispose();
  }

  Future<void> _openSeatsConsumptionPicker() async {
    final seatCtrl = TextEditingController(text: _seatsCtrl.text);
    final consCtrl = TextEditingController(text: _consumptionCtrl.text);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              14,
              16,
              MediaQuery.of(ctx).viewInsets.bottom + 18,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Số chỗ & Mức tiêu thụ',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Số chỗ ngồi',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: MauSacUngDung.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: HangSoUngDung.seatOptions.map((s) {
                    final selected = seatCtrl.text.trim() == '$s';
                    return ChoiceChip(
                      label: Text('$s chỗ'),
                      selected: selected,
                      selectedColor: MauSacUngDung.primaryLight,
                      checkmarkColor: MauSacUngDung.primary,
                      side: BorderSide(
                        color: selected ? MauSacUngDung.primary : MauSacUngDung.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected
                            ? MauSacUngDung.primaryDark
                            : MauSacUngDung.textPrimary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                      onSelected: (_) => setSt(() => seatCtrl.text = '$s'),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: seatCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setSt(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Số chỗ tùy chỉnh',
                    hintText: '4, 5, 7, 16...',
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: consCtrl,
                  onChanged: (_) => setSt(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Mức tiêu thụ nhiên liệu / Pin',
                    hintText: 'VD: 5.8L/100km hoặc 326 km/lần sạc',
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _consumptionPresets.map((c) {
                    final selected = consCtrl.text.trim() == c;
                    return ChoiceChip(
                      label: Text(c, style: const TextStyle(fontSize: 12)),
                      selected: selected,
                      selectedColor: MauSacUngDung.primaryLight,
                      checkmarkColor: MauSacUngDung.primary,
                      side: BorderSide(
                        color: selected ? MauSacUngDung.primary : MauSacUngDung.border,
                      ),
                      onSelected: (_) => setSt(() => consCtrl.text = c),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      if (seatCtrl.text.trim().isNotEmpty) {
                        _seatsCtrl.text = seatCtrl.text.trim();
                      }
                      if (consCtrl.text.trim().isNotEmpty) {
                        _consumptionCtrl.text = consCtrl.text.trim();
                      }
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text('Xác nhận'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    seatCtrl.dispose();
    consCtrl.dispose();
  }

  Future<void> _openTransmissionFuelPicker() async {
    String trans = _transmissionCtrl.text.trim().isEmpty
        ? HangSoUngDung.transmissionTypes.first
        : _transmissionCtrl.text.trim();
    String fuel = _fuelCtrl.text.trim().isEmpty
        ? HangSoUngDung.fuelTypes.first
        : _fuelCtrl.text.trim();

    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Truyền động & Nhiên liệu',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Hộp số',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: MauSacUngDung.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: HangSoUngDung.transmissionTypes.map((t) {
                    final selected = trans == t;
                    return ChoiceChip(
                      label: Text(t),
                      selected: selected,
                      selectedColor: MauSacUngDung.primaryLight,
                      checkmarkColor: MauSacUngDung.primary,
                      side: BorderSide(
                        color: selected ? MauSacUngDung.primary : MauSacUngDung.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected
                            ? MauSacUngDung.primaryDark
                            : MauSacUngDung.textPrimary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                      onSelected: (_) => setSt(() => trans = t),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Loại nhiên liệu',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: MauSacUngDung.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: HangSoUngDung.fuelTypes.map((f) {
                    final selected = fuel == f;
                    return ChoiceChip(
                      label: Text(f),
                      selected: selected,
                      selectedColor: MauSacUngDung.primaryLight,
                      checkmarkColor: MauSacUngDung.primary,
                      side: BorderSide(
                        color: selected ? MauSacUngDung.primary : MauSacUngDung.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected
                            ? MauSacUngDung.primaryDark
                            : MauSacUngDung.textPrimary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                      onSelected: (_) => setSt(() => fuel = f),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _transmissionCtrl.text = trans;
                      _fuelCtrl.text = fuel;
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text('Áp dụng'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _addCustomOption(TextEditingController ctrl, List<String> target) {
    final val = ctrl.text.trim();
    if (val.isEmpty) return;
    final exists = target.any((e) => e.toLowerCase() == val.toLowerCase());
    if (exists) {
      ctrl.clear();
      return;
    }
    setState(() {
      target.add(val);
      ctrl.clear();
    });
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: const BoxDecoration(
        color: MauSacUngDung.surface,
        border: Border(bottom: BorderSide(color: MauSacUngDung.border)),
      ),
      child: Row(
        children: List.generate(3, (i) {
          final active = _step == i;
          final completed = _step > i;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
              child: InkWell(
                onTap: () => setState(() => _step = i),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? MauSacUngDung.primary
                        : completed
                            ? MauSacUngDung.primaryLight
                            : MauSacUngDung.surfaceSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: active
                          ? MauSacUngDung.primary
                          : completed
                              ? MauSacUngDung.heroBorder
                              : MauSacUngDung.border,
                    ),
                  ),
                  child: Text(
                    _stepLabels[i],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: active
                          ? Colors.white
                          : completed
                              ? MauSacUngDung.primaryDark
                              : MauSacUngDung.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStep1Basic() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Thông tin cơ bản',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: MauSacUngDung.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        _SelectorFieldCard(
          label: 'Hãng xe',
          value: _brandCtrl.text.trim().isEmpty
              ? 'Chọn hãng xe'
              : _brandCtrl.text.trim(),
          onTap: _openBrandPicker,
        ),
        const SizedBox(height: 10),
        _InputFieldCard(
          label: 'Tên dòng xe',
          controller: _nameCtrl,
          hintText: 'VD: Hyundai Tucson 2025',
        ),
        const SizedBox(height: 10),
        _InputFieldCard(
          label: 'Biển số xe',
          controller: _plateCtrl,
          hintText: 'VD: 64A-128.45',
          tabular: true,
        ),
        const SizedBox(height: 10),
        _SelectorFieldCard(
          label: 'Số chỗ & Mức tiêu thụ',
          value:
              '${_seatsCtrl.text.trim().isEmpty ? '5' : _seatsCtrl.text.trim()} chỗ · ${_consumptionCtrl.text.trim().isEmpty ? '6.0L/100km' : _consumptionCtrl.text.trim()}',
          onTap: _openSeatsConsumptionPicker,
        ),
        const SizedBox(height: 10),
        _SelectorFieldCard(
          label: 'Truyền động & Nhiên liệu',
          value:
              '${_transmissionCtrl.text.trim().isEmpty ? 'Số tự động' : _transmissionCtrl.text.trim()} · ${_fuelCtrl.text.trim().isEmpty ? 'Xăng' : _fuelCtrl.text.trim()}',
          onTap: _openTransmissionFuelPicker,
        ),
      ],
    );
  }

  Widget _buildStep2PriceLocation() {
    final parsedPrice = int.tryParse(_priceCtrl.text.trim()) ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Giá thuê & Địa điểm nhận xe',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: MauSacUngDung.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        _InputFieldCard(
          label: 'Giá thuê mỗi ngày (VNĐ)',
          controller: _priceCtrl,
          hintText: '750000',
          keyboardType: TextInputType.number,
          tabular: true,
          helperText: parsedPrice > 0
              ? '${TienIchUngDung.dinhDangTienVnd(parsedPrice)} / ngày'
              : null,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _pricePresets.map((p) {
            final selected = parsedPrice == p;
            return ChoiceChip(
              label: Text(
                TienIchUngDung.dinhDangTienVnd(p),
                style: GiaoDienUngDung.tabularNumber.copyWith(fontSize: 12),
              ),
              selected: selected,
              selectedColor: MauSacUngDung.primaryLight,
              checkmarkColor: MauSacUngDung.primary,
              side: BorderSide(
                color: selected ? MauSacUngDung.primary : MauSacUngDung.border,
              ),
              labelStyle: TextStyle(
                color:
                    selected ? MauSacUngDung.primaryDark : MauSacUngDung.textPrimary,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              onSelected: (_) => setState(() => _priceCtrl.text = '$p'),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        _InputFieldCard(
          label: 'Địa điểm nhận xe (TP. Vĩnh Long)',
          controller: _addressCtrl,
          hintText: 'Số nhà, đường, phường...',
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _InputFieldCard(
                label: 'Vĩ độ (Lat)',
                controller: _latCtrl,
                keyboardType: TextInputType.number,
                tabular: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _InputFieldCard(
                label: 'Kinh độ (Lng)',
                controller: _lngCtrl,
                keyboardType: TextInputType.number,
                tabular: true,
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () {
              setState(() {
                _latCtrl.text = '${HangSoUngDung.defaultLat}';
                _lngCtrl.text = '${HangSoUngDung.defaultLng}';
              });
            },
            icon: const Icon(Icons.my_location_rounded, size: 16),
            label: const Text(
              'Đặt mặc định TP. Vĩnh Long',
              style: TextStyle(fontSize: 12.5),
            ),
          ),
        ),
        const SizedBox(height: 4),
        _InputFieldCard(
          label: 'Mô tả xe',
          controller: _descCtrl,
          hintText: 'Nhập điểm nổi bật, tình trạng xe...',
          maxLines: 3,
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: MauSacUngDung.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: MauSacUngDung.border),
          ),
          child: SwitchListTile(
            value: _visibleForRent,
            title: const Text(
              'Hiển thị cho thuê bên Khách hàng',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: MauSacUngDung.textPrimary,
              ),
            ),
            subtitle: Text(
              _visibleForRent
                  ? 'Khách hàng có thể tìm thấy và đặt xe này'
                  : 'Đang tạm ẩn khỏi danh sách khách hàng',
              style: const TextStyle(
                fontSize: 12,
                color: MauSacUngDung.textSecondary,
              ),
            ),
            onChanged: (v) => setState(() => _visibleForRent = v),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoGrid() {
    final tiles = <Widget>[
      for (int i = 0; i < _existingUrls.length; i++)
        _PhotoTile(
          child: Image.network(
            _existingUrls[i],
            headers: TienIchUngDung.headerAnhMang,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: MauSacUngDung.surfaceSoft,
              child: const Icon(
                Icons.directions_car,
                color: MauSacUngDung.textMuted,
              ),
            ),
          ),
          onRemove: () => setState(() => _existingUrls.removeAt(i)),
        ),
      for (int j = 0; j < _pickedBytes.length; j++)
        _PhotoTile(
          child: Image.memory(
            _pickedBytes[j],
            fit: BoxFit.cover,
          ),
          onRemove: () => setState(() {
            _pickedBytes.removeAt(j);
            _pickedFiles.removeAt(j);
          }),
        ),
      InkWell(
        onTap: _pickImages,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            color: MauSacUngDung.heroStart,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: MauSacUngDung.heroBorder, width: 1.5),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_rounded, size: 28, color: MauSacUngDung.primary),
              SizedBox(height: 4),
              Text(
                'Thêm ảnh',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: MauSacUngDung.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    ];

    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: tiles,
    );
  }

  Widget _multiSelectCard({
    required String title,
    required List<String> presets,
    required List<String> selected,
    required TextEditingController customCtrl,
    required String hintText,
  }) {
    final options = <String>[
      ...presets,
      ...selected.where(
        (s) => !presets.any((p) => p.toLowerCase() == s.toLowerCase()),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MauSacUngDung.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MauSacUngDung.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: MauSacUngDung.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${selected.length} đã chọn',
                  style: GiaoDienUngDung.tabularNumber.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: MauSacUngDung.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: options.map((opt) {
              final isSelected = selected.any(
                (s) => s.toLowerCase() == opt.toLowerCase(),
              );
              return FilterChip(
                label: Text(opt, style: const TextStyle(fontSize: 12)),
                selected: isSelected,
                selectedColor: MauSacUngDung.primaryLight,
                checkmarkColor: MauSacUngDung.primary,
                side: BorderSide(
                  color: isSelected ? MauSacUngDung.primary : MauSacUngDung.border,
                ),
                labelStyle: TextStyle(
                  color: isSelected
                      ? MauSacUngDung.primaryDark
                      : MauSacUngDung.textPrimary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
                onSelected: (checked) {
                  setState(() {
                    if (checked) {
                      if (!selected.any(
                        (s) => s.toLowerCase() == opt.toLowerCase(),
                      )) {
                        selected.add(opt);
                      }
                    } else {
                      selected.removeWhere(
                        (s) => s.toLowerCase() == opt.toLowerCase(),
                      );
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: customCtrl,
                  decoration: InputDecoration(
                    hintText: hintText,
                    isDense: true,
                  ),
                  onSubmitted: (_) => _addCustomOption(customCtrl, selected),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => _addCustomOption(customCtrl, selected),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
                child: const Text('Thêm'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep3MediaFeatures() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Giấy tờ pháp lý bắt buộc',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: MauSacUngDung.textPrimary,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _uploadedLegalDocCount == 3
                    ? MauSacUngDung.successBg
                    : MauSacUngDung.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$_uploadedLegalDocCount/3',
                style: GiaoDienUngDung.tabularNumber.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: _uploadedLegalDocCount == 3
                      ? MauSacUngDung.success
                      : MauSacUngDung.primaryDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Chỉ khách hàng đã thuê xe này mới có quyền xem các giấy tờ pháp lý.',
          style: TextStyle(
            fontSize: 12.5,
            color: MauSacUngDung.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        _LegalDocUploadRow(
          icon: Icons.description_outlined,
          title: 'Giấy đăng ký xe (Cà vẹt)',
          hasDoc: _registrationDocBytes != null ||
              _registrationDocUrl.isNotEmpty,
          onUpload: () => _pickLegalDoc((f, b) {
            _registrationDocFile = f;
            _registrationDocBytes = b;
          }),
          onManage: () => _showUploadedDocActions(
            title: 'Giấy đăng ký xe (Cà vẹt)',
            bytes: _registrationDocBytes,
            existingUrl: _registrationDocUrl,
            onReplace: () => _pickLegalDoc((f, b) {
              _registrationDocFile = f;
              _registrationDocBytes = b;
            }),
            onRemove: () => setState(() {
              _registrationDocFile = null;
              _registrationDocBytes = null;
              _registrationDocUrl = '';
            }),
          ),
        ),
        const SizedBox(height: 8),
        _LegalDocUploadRow(
          icon: Icons.fact_check_outlined,
          title: 'Giấy chứng nhận đăng kiểm',
          hasDoc:
              _inspectionDocBytes != null || _inspectionDocUrl.isNotEmpty,
          onUpload: () => _pickLegalDoc((f, b) {
            _inspectionDocFile = f;
            _inspectionDocBytes = b;
          }),
          onManage: () => _showUploadedDocActions(
            title: 'Giấy chứng nhận đăng kiểm',
            bytes: _inspectionDocBytes,
            existingUrl: _inspectionDocUrl,
            onReplace: () => _pickLegalDoc((f, b) {
              _inspectionDocFile = f;
              _inspectionDocBytes = b;
            }),
            onRemove: () => setState(() {
              _inspectionDocFile = null;
              _inspectionDocBytes = null;
              _inspectionDocUrl = '';
            }),
          ),
        ),
        const SizedBox(height: 8),
        _LegalDocUploadRow(
          icon: Icons.policy_outlined,
          title: 'Bảo hiểm dân sự bắt buộc',
          hasDoc: _insuranceDocBytes != null || _insuranceDocUrl.isNotEmpty,
          onUpload: () => _pickLegalDoc((f, b) {
            _insuranceDocFile = f;
            _insuranceDocBytes = b;
          }),
          onManage: () => _showUploadedDocActions(
            title: 'Bảo hiểm dân sự bắt buộc',
            bytes: _insuranceDocBytes,
            existingUrl: _insuranceDocUrl,
            onReplace: () => _pickLegalDoc((f, b) {
              _insuranceDocFile = f;
              _insuranceDocBytes = b;
            }),
            onRemove: () => setState(() {
              _insuranceDocFile = null;
              _insuranceDocBytes = null;
              _insuranceDocUrl = '';
            }),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Hình ảnh xe ($_totalImages ảnh)',
          style: GiaoDienUngDung.tabularNumber.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: MauSacUngDung.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Chạm + Thêm ảnh để tải ảnh lên, chạm × để xóa ảnh.',
          style: TextStyle(
            fontSize: 12.5,
            color: MauSacUngDung.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        _buildPhotoGrid(),
        const SizedBox(height: 16),
        _multiSelectCard(
          title: 'Tiện nghi xe',
          presets: HangSoUngDung.vehicleAmenityPresets,
          selected: _amenities,
          customCtrl: _customAmenityCtrl,
          hintText: 'Thêm tiện nghi khác...',
        ),
        const SizedBox(height: 12),
        _multiSelectCard(
          title: 'Quy định sử dụng xe',
          presets: HangSoUngDung.vehicleRulePresets,
          selected: _rules,
          customCtrl: _customRuleCtrl,
          hintText: 'Thêm quy định khác...',
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(
          color: MauSacUngDung.surface,
          border: Border(top: BorderSide(color: MauSacUngDung.border)),
        ),
        child: Row(
          children: [
            if (_step == 0 && _isEdit) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving ? null : _save,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  child: const Text('Lưu ngay'),
                ),
              ),
              const SizedBox(width: 10),
            ] else if (_step > 0) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving ? null : () => setState(() => _step--),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  child: const Text('Quay lại'),
                ),
              ),
              const SizedBox(width: 10),
            ],
            if (_step == 1 && _isEdit) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving ? null : _save,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  child: const Text('Lưu'),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              flex: _step == 1 && _isEdit ? 2 : 1,
              child: ElevatedButton(
                onPressed: _saving
                    ? null
                    : _step < 2
                        ? _nextStep
                        : _save,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _step < 2
                            ? 'Tiếp tục'
                            : _isEdit
                                ? 'Lưu thay đổi'
                                : 'Thêm xe mới',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MauSacUngDung.background,
      appBar: AppBar(
        backgroundColor: MauSacUngDung.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          _isEdit ? 'Sửa thông tin xe' : 'Thêm xe mới',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: MauSacUngDung.textPrimary,
          ),
        ),
        actions: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: MauSacUngDung.surfaceSoft,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: MauSacUngDung.border),
              ),
              child: Text(
                'Bước ${_step + 1}/3',
                style: GiaoDienUngDung.tabularNumber.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: MauSacUngDung.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStepIndicator(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                if (_step == 0)
                  _buildStep1Basic()
                else if (_step == 1)
                  _buildStep2PriceLocation()
                else
                  _buildStep3MediaFeatures(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }
}

class _SelectorFieldCard extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _SelectorFieldCard({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MauSacUngDung.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: MauSacUngDung.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        color: MauSacUngDung.textMuted,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GiaoDienUngDung.tabularNumber.copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: MauSacUngDung.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: MauSacUngDung.textSecondary,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputFieldCard extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool tabular;
  final String? helperText;
  final ValueChanged<String>? onChanged;

  const _InputFieldCard({
    required this.label,
    required this.controller,
    this.hintText,
    this.keyboardType,
    this.maxLines = 1,
    this.tabular = false,
    this.helperText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          decoration: BoxDecoration(
            color: MauSacUngDung.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: MauSacUngDung.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: MauSacUngDung.textMuted,
                ),
              ),
              TextField(
                controller: controller,
                keyboardType: keyboardType,
                maxLines: maxLines,
                onChanged: onChanged,
                style: (tabular ? GiaoDienUngDung.tabularNumber : const TextStyle())
                    .copyWith(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: MauSacUngDung.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: MauSacUngDung.textMuted,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.only(top: 4, bottom: 2),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                ),
              ),
            ],
          ),
        ),
        if (helperText != null && helperText!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              helperText!,
              style: GiaoDienUngDung.tabularNumber.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: MauSacUngDung.primary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _LegalDocUploadRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool hasDoc;
  final VoidCallback onUpload;
  final VoidCallback onManage;

  const _LegalDocUploadRow({
    required this.icon,
    required this.title,
    required this.hasDoc,
    required this.onUpload,
    required this.onManage,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MauSacUngDung.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: hasDoc ? onManage : onUpload,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasDoc ? MauSacUngDung.successBorder : MauSacUngDung.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 22,
                color: hasDoc ? MauSacUngDung.success : MauSacUngDung.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: MauSacUngDung.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (hasDoc)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: MauSacUngDung.successBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Đã tải lên ✓',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: MauSacUngDung.success,
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: MauSacUngDung.heroStart,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: MauSacUngDung.primary),
                  ),
                  child: const Text(
                    '+ Tải ảnh lên',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: MauSacUngDung.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  final Widget child;
  final VoidCallback onRemove;

  const _PhotoTile({
    required this.child,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: child,
        ),
        Positioned(
          top: 6,
          left: 6,
          child: Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              size: 20,
              color: MauSacUngDung.success,
            ),
          ),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: Material(
            color: Colors.white.withValues(alpha: 0.92),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onRemove,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: MauSacUngDung.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
