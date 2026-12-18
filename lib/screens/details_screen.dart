import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/item_model.dart';

class ItemDetailsScreen extends StatefulWidget {
  final ItemModel item;

  const ItemDetailsScreen({super.key, required this.item});

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  late ItemModel _item;
  bool _modified = false;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  Future<void> _onEdit() async {
    final updated = await Navigator.pushNamed(
      context,
      '/edit',
      arguments: _item,
    );
    if (updated is ItemModel && mounted) {
      setState(() {
        _item = updated;
        _modified = true;
      });
    }
  }

  Future<void> _onDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Delete "${_item.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kMaroon,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.pop(context, 'deleted');
    }
  }

  Widget _buildItemImage() {
    if (_item.imagePath != null && File(_item.imagePath!).existsSync()) {
      return Image.file(
        File(_item.imagePath!),
        width: double.infinity,
        height: 220,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: 220,
          color: kCardGrey,
          child: const Icon(Icons.inventory_2_outlined, size: 60),
        ),
      );
    }
    return Image.network(
      _item.imageUrl,
      width: double.infinity,
      height: 220,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        height: 220,
        color: kCardGrey,
        child: const Icon(Icons.inventory_2_outlined, size: 60),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lost = _item.status.toLowerCase() == 'lost';
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pop(context, _modified ? _item : null);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Item Details'),
          actions: [
            IconButton(icon: const Icon(Icons.edit), onPressed: _onEdit),
            IconButton(icon: const Icon(Icons.delete), onPressed: _onDelete),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: _buildItemImage(),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: (lost ? kMaroon : kNavyMid).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _item.status.toUpperCase(),
                      style: TextStyle(
                        color: lost ? kMaroon : kNavyMid,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Quantity: ${_item.copies}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: kNavy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _item.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: kNavy,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${_item.author} • ${_item.zone}',
                style: const TextStyle(
                  color: Color(0xFF475569),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'ID: ${_item.id} • Year: ${_item.year} • Category: ${_item.category}',
                style: const TextStyle(color: Color(0xFF475569)),
              ),
              const SizedBox(height: 6),
              Text(
                'Time: ${_item.time}',
                style: const TextStyle(color: Color(0xFF475569)),
              ),
              const SizedBox(height: 16),
              const Text(
                'Description',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: kNavy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _item.description.isEmpty
                    ? 'No description added.'
                    : _item.description,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kMaroon,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () =>
                      Navigator.pop(context, _modified ? _item : null),
                  child: const Text(
                    'Back to Home',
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