import 'package:flutter/material.dart';
import '../data/lost_found_db.dart';
import '../data/prefs_helper.dart';
import '../theme/app_theme.dart';
import '../models/item_model.dart';
import '../widgets/item_card.dart';

class MainDashboardScreen extends StatefulWidget {
  const MainDashboardScreen({super.key});

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  List<ItemModel> _items = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _savedCategory = '';
  String _savedZone = 'All';
  int _filterVersion = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      String savedCat = 'All';
      String savedZone = 'All';
      try {
        final filters = await PrefsHelper.getFilters();
        savedCat = filters.category;
        savedZone = filters.zone;
      } catch (e) {
        debugPrint('Prefs error: $e');
      }

      final items = await LostFoundDb.instance.getItems();
      if (!mounted) return;
      setState(() {
        _savedCategory = savedCat;
        _savedZone = savedZone;
        _items = items;
        _filterVersion++;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Load error: $e');
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load items: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleFiltersChanged(String category, String zone) async {
    _savedCategory = category;
    _savedZone = zone;
    await PrefsHelper.saveFilters(category: category, zone: zone);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _goAdd() async {
    final created = await Navigator.pushNamed(context, '/add');
    if (created is ItemModel && mounted) {
      await LostFoundDb.instance.insertItem(created);
      await _loadData();
      if (!mounted) return;
      _showSnack('Added "${created.title}"');
    }
  }

  Future<void> _openDetail(ItemModel target) async {
    final result = await Navigator.pushNamed(
      context,
      '/details',
      arguments: target,
    );
    if (!mounted || result == null) return;

    if (result == 'deleted') {
      await LostFoundDb.instance.deleteItem(target.id);
      await _loadData();
      if (!mounted) return;
      _showSnack('Deleted "${target.title}"');
    } else if (result is ItemModel) {
      await LostFoundDb.instance.updateItem(result);
      await _loadData();
      if (!mounted) return;
      _showSnack('Updated "${result.title}"');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 44, 16, 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [kNavy, kNavyMid, kMaroon]),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DHAMTOR FINDER',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'S Block & C Block • COMSATS',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.home),
                title: const Text('Home'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Report Item'),
                onTap: () async {
                  Navigator.pop(context);
                  await _goAdd();
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('About'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/about');
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushReplacementNamed(context, '/login');
                },
              ),
            ],
          ),
        ),
        appBar: AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [kNavy, kNavyMid, kMaroon]),
            ),
          ),
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DHAMTOR CS & SE FINDER',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  letterSpacing: 0.8,
                ),
              ),
              Text(
                'S Block & C Block • COMSATS Abbottabad',
                style: TextStyle(fontSize: 11, color: Colors.white70),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const CircleAvatar(
                radius: 16,
                backgroundImage: NetworkImage(kAvatarImg),
              ),
              onPressed: () => Navigator.pushNamed(context, '/about'),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Color(0xFFFDA4AF),
            indicatorWeight: 3.5,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'All'),
              Tab(text: 'Lost'),
              Tab(text: 'Found'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ItemsListTab(
              key: ValueKey('All_$_filterVersion'),
              statusTab: 'All',
              items: _items,
              isLoading: _isLoading,
              errorMessage: _errorMessage,
              initialCategory: _savedCategory,
              initialZone: _savedZone,
              onRetry: _loadData,
              onItemTap: _openDetail,
              onFiltersChanged: _handleFiltersChanged,
            ),
            ItemsListTab(
              key: ValueKey('Lost_$_filterVersion'),
              statusTab: 'Lost',
              items: _items,
              isLoading: _isLoading,
              errorMessage: _errorMessage,
              initialCategory: _savedCategory,
              initialZone: _savedZone,
              onRetry: _loadData,
              onItemTap: _openDetail,
              onFiltersChanged: _handleFiltersChanged,
            ),
            ItemsListTab(
              key: ValueKey('Found_$_filterVersion'),
              statusTab: 'Found',
              items: _items,
              isLoading: _isLoading,
              errorMessage: _errorMessage,
              initialCategory: _savedCategory,
              initialZone: _savedZone,
              onRetry: _loadData,
              onItemTap: _openDetail,
              onFiltersChanged: _handleFiltersChanged,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: kMaroon,
          foregroundColor: Colors.white,
          onPressed: _goAdd,
          icon: const Icon(Icons.add),
          label: const Text(
            'Report Item',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

class ItemsListTab extends StatefulWidget {
  final String statusTab;
  final List<ItemModel> items;
  final bool isLoading;
  final String? errorMessage;
  final String initialCategory;
  final String initialZone;
  final Future<void> Function() onRetry;
  final Future<void> Function(ItemModel item) onItemTap;
  final Future<void> Function(String category, String zone) onFiltersChanged;

  const ItemsListTab({
    super.key,
    required this.statusTab,
    required this.items,
    required this.isLoading,
    required this.errorMessage,
    required this.initialCategory,
    required this.initialZone,
    required this.onRetry,
    required this.onItemTap,
    required this.onFiltersChanged,
  });

  @override
  State<ItemsListTab> createState() => _ItemsListTabState();
}

class _ItemsListTabState extends State<ItemsListTab> {
  late final TextEditingController _catCtrl;
  late String _catFilter;
  late String _zoneGroup;

  @override
  void initState() {
    super.initState();
    _catFilter = widget.initialCategory;
    _catCtrl = TextEditingController(text: _catFilter);
    _zoneGroup = widget.initialZone;
  }

  @override
  void dispose() {
    _catCtrl.dispose();
    super.dispose();
  }

  bool _zoneMatch(String z) {
    if (_zoneGroup == 'S Block') return z.startsWith('S Block');
    if (_zoneGroup == 'C Block') return z.startsWith('C Block');
    if (_zoneGroup == 'Cafe & Sitting') {
      return z.contains('Cafe') || z.contains('Sitting');
    }
    if (_zoneGroup == 'Washrooms') return z.contains('Washroom');
    return true;
  }

  Future<void> _updateFilters({String? category, String? zone}) async {
    setState(() {
      if (category != null) _catFilter = category;
      if (zone != null) _zoneGroup = zone;
    });
    await widget.onFiltersChanged(_catFilter, _zoneGroup);
  }

  @override
  Widget build(BuildContext context) {
    final cats = [
      ('Gadgets', 'Electronics', Icons.phone_android, const Color(0xFFCBD5E1), kNavy),
      ('Docs', 'Documents', Icons.badge_outlined, const Color(0xFFFBCFE8), kMaroon),
      ('Specs', 'Accessories', Icons.vpn_key_outlined, const Color(0xFFBFDBFE), kNavyMid),
      ('Bags', 'Bags', Icons.backpack_outlined, const Color(0xFFFBCFE8), kMaroon),
      ('Bottles', 'Bottle', Icons.local_drink, const Color(0xFFCBD5E1), kNavy),
    ];
    final groups = ['All', 'S Block', 'C Block', 'Cafe & Sitting', 'Washrooms'];

    final filtered = widget.items.where((item) {
      final matchesTab =
          widget.statusTab == 'All' || item.status == widget.statusTab;
      final matchesCat = _catFilter.isEmpty ||
          item.category.toLowerCase().contains(_catFilter.toLowerCase());
      final matchesZone = _zoneMatch(item.zone);
      return matchesTab && matchesCat && matchesZone;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _catCtrl,
          onChanged: (v) => _updateFilters(category: v.trim()),
          decoration: deco(
            'Filter Category',
            hint: 'Electronics, Bags, Bottle...',
            prefix: const Icon(Icons.search, color: kMaroon),
            suffix: _catFilter.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _catCtrl.clear();
                      _updateFilters(category: '');
                    },
                  ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Campus Architecture Zones',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kNavy),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: groups.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final g = groups[i];
              final sel = _zoneGroup == g;
              return ChoiceChip(
                label: Text(
                  g,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: sel ? Colors.white : kNavy,
                  ),
                ),
                selected: sel,
                selectedColor: kMaroon,
                backgroundColor: kCardGrey,
                onSelected: (_) => _updateFilters(zone: g),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Categories',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kNavy),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: cats.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final c = cats[i];
              return InkWell(
                onTap: () {
                  _catCtrl.text = c.$2;
                  _updateFilters(category: c.$2);
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 78,
                  decoration: BoxDecoration(
                    color: c.$4,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: c.$5.withValues(alpha: 0.35),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 19,
                        backgroundColor: c.$5,
                        child: Icon(c.$3, color: Colors.white, size: 20),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        c.$1,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: kNavy,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        if (widget.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (widget.errorMessage != null)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: kCardGrey,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: kBorderGrey),
            ),
            child: Column(
              children: [
                Text(
                  widget.errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: kNavy, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kMaroon,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: widget.onRetry,
                  child: const Text('Retry'),
                ),
              ],
            ),
          )
        else if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: kCardGrey,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: kBorderGrey),
            ),
            child: const Center(
              child: Text(
                'No items found',
                style: TextStyle(color: kNavy, fontWeight: FontWeight.w600),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            itemBuilder: (_, index) {
              final item = filtered[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ItemCard(
                  item: item,
                  onTap: () => widget.onItemTap(item),
                ),
              );
            },
          ),
      ],
    );
  }
}