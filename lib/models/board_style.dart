enum BoardStyle {
  classic(
    'classic',
    'Classic Wood',
    0,
    'Polished timber with the original brass lotus.',
  ),
  walnut(
    'walnut',
    'Royal Walnut',
    250,
    'Dark heartwood with a hand-cut fluted frame.',
  ),
  marble(
    'marble',
    'Royal Marble',
    500,
    'Ivory marble traced with fine veins and gold inlay.',
  ),
  kerala(
    'kerala',
    'Ancient Kerala',
    750,
    'Weathered temple stone with a carved palm-leaf border.',
  ),
  blackGold(
    'black-gold',
    'Black & Gold',
    1000,
    'Black lacquer with stepped gold marquetry.',
  ),
  galaxy(
    'galaxy',
    'Neon Galaxy',
    1500,
    'Blue and violet constellations around an orbital finish.',
  );

  const BoardStyle(this.id, this.title, this.price, this.description);
  final String id, title, description;
  final int price;

  static BoardStyle? byId(Object? id) {
    for (final style in values) {
      if (style.id == id) return style;
    }
    return null;
  }
}
