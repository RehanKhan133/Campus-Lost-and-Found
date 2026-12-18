import '../theme/app_theme.dart';

class ItemModel {
  final String id, title, author, status, zone, time, imageUrl, description, category;
  final String? imagePath;
  final int copies, year;
  final DateTime? addedOn, updatedOn;

  const ItemModel({
    required this.id,
    required this.title,
    required this.author,
    required this.status,
    required this.zone,
    required this.time,
    required this.imageUrl,
    this.imagePath,
    required this.description,
    required this.category,
    required this.copies,
    required this.year,
    this.addedOn,
    this.updatedOn,
  });

  ItemModel copyWith({
    String? id,
    String? title,
    String? author,
    String? status,
    String? zone,
    String? time,
    String? imageUrl,
    String? imagePath,
    String? description,
    String? category,
    int? copies,
    int? year,
    DateTime? addedOn,
    DateTime? updatedOn,
  }) {
    return ItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      status: status ?? this.status,
      zone: zone ?? this.zone,
      time: time ?? this.time,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePath: imagePath ?? this.imagePath,
      description: description ?? this.description,
      category: category ?? this.category,
      copies: copies ?? this.copies,
      year: year ?? this.year,
      addedOn: addedOn ?? this.addedOn,
      updatedOn: updatedOn ?? this.updatedOn,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'status': status,
      'zone': zone,
      'time': time,
      'imageUrl': imageUrl,
      'imagePath': imagePath,
      'description': description,
      'category': category,
      'copies': copies,
      'year': year,
      'addedOn': addedOn?.toIso8601String(),
      'updatedOn': updatedOn?.toIso8601String(),
    };
  }

  factory ItemModel.fromMap(Map<String, dynamic> map) {
    return ItemModel(
      id: map['id'] as String,
      title: map['title'] as String,
      author: map['author'] as String,
      status: map['status'] as String,
      zone: map['zone'] as String,
      time: map['time'] as String,
      imageUrl: (map['imageUrl'] as String?) ?? kFallbackImg,
      imagePath: map['imagePath'] as String?,
      description: (map['description'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'General',
      copies: (map['copies'] as int?) ?? 1,
      year: (map['year'] as int?) ?? DateTime.now().year,
      addedOn: map['addedOn'] != null
          ? DateTime.tryParse(map['addedOn'] as String)
          : null,
      updatedOn: map['updatedOn'] != null
          ? DateTime.tryParse(map['updatedOn'] as String)
          : null,
    );
  }
}

final List<ItemModel> kDummyItems = [
  ItemModel(
    id: 'ITM-101',
    title: 'Black Wireless Earbuds',
    author: 'Bilal Ahmed',
    status: 'Lost',
    zone: 'C Block • Classes & Labs Floor 2',
    time: '10:15 AM',
    imageUrl: kFallbackImg,
    description: 'Left on the back desk after the morning lab session.',
    category: 'Electronics',
    copies: 1,
    year: 2026,
    addedOn: DateTime(2026, 12, 16, 10, 15),
  ),
  ItemModel(
    id: 'ITM-102',
    title: 'COMSATS Student ID Card',
    author: 'Ayesha Khan',
    status: 'Found',
    zone: 'S Block • Student Floor 1',
    time: '11:30 AM',
    imageUrl: kFallbackImg,
    description: 'Found near the notice board; kept with floor staff.',
    category: 'Documents',
    copies: 1,
    year: 2026,
    addedOn: DateTime(2026, 12, 16, 11, 30),
  ),
  ItemModel(
    id: 'ITM-103',
    title: 'Grey Canvas Backpack',
    author: 'Usman Tariq',
    status: 'Lost',
    zone: 'C Block • Cafe (Right by Road)',
    time: '01:05 PM',
    imageUrl: kFallbackImg,
    description: 'Contains notebooks and a scientific calculator.',
    category: 'Bags',
    copies: 1,
    year: 2026,
    addedOn: DateTime(2026, 12, 16, 13, 5),
  ),
  ItemModel(
    id: 'ITM-104',
    title: 'Steel Insulated Water Bottle',
    author: 'Hina Farooq',
    status: 'Found',
    zone: 'S Block • Front Lawn & Garden',
    time: '02:20 PM',
    imageUrl: kFallbackImg,
    description: 'Matte blue bottle found on a garden bench.',
    category: 'Bottle',
    copies: 1,
    year: 2026,
    addedOn: DateTime(2026, 12, 16, 14, 20),
  ),
  ItemModel(
    id: 'ITM-105',
    title: 'Dorm Room Keychain & Tag',
    author: 'Hamza Raza',
    status: 'Lost',
    zone: 'S Block • Backside Masjid',
    time: '04:00 PM',
    imageUrl: kFallbackImg,
    description: 'Two keys on a red strap.',
    category: 'Accessories',
    copies: 1,
    year: 2026,
    addedOn: DateTime(2026, 12, 16, 16, 0),
  ),
];