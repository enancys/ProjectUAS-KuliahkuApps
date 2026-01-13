class MenuModel {
  final int id;
  final String title;
  final String icon;
  final String route;
  final int order;

  MenuModel({
    this.id = 0,
    required this.title,
    required this.icon,
    this.route = '',
    this.order = 0,
  });

  factory MenuModel.fromJson(Map<String, dynamic> json) {
    return MenuModel(
      id: json['id'] ?? 0,
      title: json['title'],
      icon: json['icon'],
      route: json['route'] ?? '',
      order: json['order'] ?? 0,
    );
  }
}
