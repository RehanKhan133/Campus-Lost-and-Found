import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';
import '../models/item_model.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _key = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _author = TextEditingController();
  final _copies = TextEditingController(text: '1');
  final _year = TextEditingController(text: '${DateTime.now().year}');
  final _desc = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String _status = 'Lost';
  String _zone = kCampusZones.length > 1 ? kCampusZones[1] : kCampusZones.first;
  String _cat = 'Electronics';
  final String _img = kFallbackImg;
  String? _imagePath;

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _copies.dispose();
    _year.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 75,
      );
      if (picked != null && mounted) {
        setState(() => _imagePath = picked.path);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select image: $e')),
      );
    }
  }

  void _save() {
    if (!_key.currentState!.validate()) return;
    final currentYear = DateTime.now().year;
    final now = DateTime.now();
    final created = ItemModel(
      id: 'ITEM-${now.millisecondsSinceEpoch}',
      title: _title.text.trim(),
      author: _author.text.trim(),
      status: _status,
      zone: _zone,
      time: fmtDate(now),
      imageUrl: _img,
      imagePath: _imagePath,
      description: _desc.text.trim().isEmpty
          ? 'Reported in $_zone.'
          : _desc.text.trim(),
      category: _cat,
      copies: int.parse(_copies.text.trim()),
      year: int.tryParse(_year.text.trim()) ?? currentYear,
      addedOn: now,
    );
    Navigator.pop(context, created);
  }

  Widget _buildPreview() {
    if (_imagePath != null && File(_imagePath!).existsSync()) {
      return Image.file(
        File(_imagePath!),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 50),
      );
    }
    return Image.network(
      _img,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 50),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;
    return Scaffold(
      appBar: AppBar(title: const Text('Report / Add Item')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _key,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 160,
                decoration: BoxDecoration(
                  color: kCardGrey,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kBorderGrey),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: _buildPreview(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Camera'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Gallery'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _title,
                decoration: deco('Title *', hint: 'e.g. Black Wallet'),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _author,
                decoration: deco('Reporter / Owner *', hint: 'e.g. Ahmed Khan'),
                validator: (v) => ((v ?? '').trim().length < 2)
                    ? 'Enter at least 2 characters'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _copies,
                      keyboardType: TextInputType.number,
                      decoration: deco('Quantity (1-20) *'),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        return (n != null && n >= 1 && n <= 20)
                            ? null
                            : '1 to 20';
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _year,
                      keyboardType: TextInputType.number,
                      decoration: deco('Year *'),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        return (n != null && n >= 2020 && n <= currentYear)
                            ? null
                            : '2020-$currentYear';
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _status,
                items: const [
                  DropdownMenuItem(value: 'Lost', child: Text('Lost')),
                  DropdownMenuItem(value: 'Found', child: Text('Found')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _status = v);
                },
                decoration: deco('Status'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _zone,
                isExpanded: true,
                items: kCampusZones
                    .map((z) => DropdownMenuItem(value: z, child: Text(z)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _zone = v);
                },
                decoration: deco('Zone'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _cat,
                isExpanded: true,
                items: kCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _cat = v);
                },
                decoration: deco('Category'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _desc,
                maxLines: 3,
                decoration: deco(
                  'Description',
                  hint: 'Color, brand, where found/lost...',
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kMaroon,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _save,
                  child: const Text(
                    'Save Item',
                    style: TextStyle(fontWeight: FontWeight.bold),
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