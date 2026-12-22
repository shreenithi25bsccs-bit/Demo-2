class StarterItem {
  const StarterItem({required this.name, required this.cost});

  final String name;
  final String cost;

  Map<String, dynamic> toJson() => {'name': name, 'cost': cost};

  factory StarterItem.fromJson(Map<String, dynamic> json) =>
      StarterItem(name: json['name'] as String, cost: json['cost'] as String);
}

class Hobby {
  const Hobby({
    required this.id,
    required this.name,
    required this.category,
    required this.tagline,
    required this.description,
    required this.emoji,
    required this.accentHex,
    required this.energy,
    required this.minutesPerDay,
    required this.costLevel,
    required this.setting,
    required this.sociality,
    required this.styles,
    required this.starterList,
    required this.challengeDays,
  });

  final String id;
  final String name;
  final String category;
  final String tagline;
  final String description;
  final String emoji;
  final int accentHex;
  final String energy; // low | gentle | active
  final int minutesPerDay;
  final String costLevel; // Free | Under $10 | Under $20
  final String setting; // indoor | outdoor | both
  final String sociality; // solo | social | either
  final List<String> styles;
  final List<StarterItem> starterList;
  final List<String> challengeDays; // exactly 7 beginner steps

  String get estimatedStarterCost {
    final numeric = starterList
        .map((item) => double.tryParse(item.cost.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0)
        .fold(0.0, (sum, value) => sum + value);
    return numeric == 0 ? 'Free' : '~\$${numeric.toStringAsFixed(0)}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'tagline': tagline,
        'description': description,
        'emoji': emoji,
        'accentHex': accentHex,
        'energy': energy,
        'minutesPerDay': minutesPerDay,
        'costLevel': costLevel,
        'setting': setting,
        'sociality': sociality,
        'styles': styles,
        'starterList': starterList.map((e) => e.toJson()).toList(),
        'challengeDays': challengeDays,
      };

  factory Hobby.fromJson(Map<String, dynamic> json) => Hobby(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        tagline: json['tagline'] as String,
        description: json['description'] as String,
        emoji: json['emoji'] as String,
        accentHex: json['accentHex'] as int,
        energy: json['energy'] as String,
        minutesPerDay: json['minutesPerDay'] as int,
        costLevel: json['costLevel'] as String,
        setting: json['setting'] as String,
        sociality: json['sociality'] as String,
        styles: (json['styles'] as List<dynamic>).cast<String>(),
        starterList: (json['starterList'] as List<dynamic>)
            .map((e) => StarterItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        challengeDays: (json['challengeDays'] as List<dynamic>).cast<String>(),
      );
}
