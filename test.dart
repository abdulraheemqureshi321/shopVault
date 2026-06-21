void main() {
  final banners = [
    {'color1': 0xFF8B5CF6, 'color2': 0xFF6366F1, 'title': 'Summer Sale', 'sub': 'Up to 50% off on electronics', 'icon': 123},
  ];
  final b = banners[0];
  print(b['color1'].runtimeType);
  print(b['color1'] as int);
}
