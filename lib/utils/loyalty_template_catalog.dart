import 'package:tapni_app/models/invitation_design.dart';
import 'package:tapni_app/models/loyalty_card_design.dart';

/// Curated loyalty stamp-card templates (choose → customize → publish).
///
/// Each template's artwork (ribbons, mascots, leaves, splatter, a real car...)
/// is a genuine illustrated asset under assets/images/png/loyalty_templates/,
/// not a hand-drawn vector shape — only the editable bits (title, subtitle,
/// stamp grid) are live layers on top of it.
class LoyaltyTemplateCatalog {
  LoyaltyTemplateCatalog._();

  static const categories = <Map<String, String>>[
    {'id': 'cafe', 'name': 'Cafe', 'nameAr': 'مقهى', 'icon': 'local_cafe'},
    {'id': 'restaurant', 'name': 'Restaurant', 'nameAr': 'مطعم', 'icon': 'restaurant'},
    {'id': 'retail', 'name': 'Retail', 'nameAr': 'تجزئة', 'icon': 'storefront'},
    {'id': 'salon', 'name': 'Salon', 'nameAr': 'صالون', 'icon': 'content_cut'},
    {'id': 'other', 'name': 'Other', 'nameAr': 'أخرى', 'icon': 'more_horiz'},
  ];

  static List<LoyaltyTemplate> get all => _templates;

  static List<Map<String, String>> get usedCategories => categories
      .where((c) => _templates.any((t) => t.category == c['id']))
      .toList();

  static List<LoyaltyTemplate> filter({String? category}) {
    return _templates.where((t) {
      if (category != null && category.isNotEmpty && t.category != category) {
        return false;
      }
      return true;
    }).toList();
  }

  static LoyaltyTemplate? byId(String id) {
    try {
      return _templates.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  static DesignLayer _img(
    String Function() id,
    String src, {
    required double x,
    required double y,
    required double width,
    required double height,
    String boxFit = 'contain',
    int zIndex = 2,
    double rotation = 0,
  }) {
    return DesignLayer(
      id: id(),
      type: DesignLayerType.image,
      imageSrc: src,
      boxFit: boxFit,
      x: x,
      y: y,
      width: width,
      height: height,
      zIndex: zIndex,
      rotation: rotation,
      locked: true,
    );
  }

  /// Centered overlay image: give the center point + a width fraction, the
  /// height fraction is derived from [ratio] (image px-width/px-height) and
  /// the card's own [aspect] (width/height) so the artwork isn't stretched.
  static DesignLayer _centeredImg(
    String Function() id,
    String src, {
    required double cx,
    required double cy,
    required double w,
    required double ratio,
    required double aspect,
    int zIndex = 4,
  }) {
    final h = w * aspect / ratio;
    return _img(id, src,
        x: cx - w / 2, y: cy - h / 2, width: w, height: h, zIndex: zIndex);
  }

  /// A stampGrid layer. [cols] forces a column count (instead of the
  /// auto-pick by count); negative starts a staggered brick pattern with a
  /// *full* row first, positive starts it with a *short* row first — 0 means
  /// a plain uniform grid.
  static DesignLayer _grid(
    String Function() id,
    int count, {
    required double x,
    required double y,
    required double width,
    required double height,
    int cols = 0,
    bool staggered = false,
    bool staggerStartFull = false,
  }) {
    return DesignLayer(
      id: id(),
      type: DesignLayerType.stampGrid,
      fieldKey: 'stampGrid',
      text: '$count',
      shape: 'circle',
      x: x,
      y: y,
      width: width,
      height: height,
      zIndex: 3,
      locked: true,
      italic: staggered,
      borderWidth: staggerStartFull ? -cols.toDouble() : cols.toDouble(),
    );
  }

  static final List<LoyaltyTemplate> _templates = [
    LoyaltyTemplate(
      id: 'salford_ribbons',
      name: 'Salford & Co.',
      nameAr: 'سالفورد آند كو',
      category: 'retail',
      previewColor: '#FBE2E5',
      accentColor: '#C44A65',
      build: _buildSalford,
    ),
    LoyaltyTemplate(
      id: 'coffee_shop_mascot',
      name: 'Coffee Shop',
      nameAr: 'محل القهوة',
      category: 'cafe',
      previewColor: '#FAEEDF',
      accentColor: '#A66337',
      build: _buildCoffeeShop,
    ),
    LoyaltyTemplate(
      id: 'salon_sixth_free',
      name: 'Blush Salon',
      nameAr: 'صالون وردي',
      category: 'salon',
      previewColor: '#F7CDD2',
      accentColor: '#A6314A',
      build: _buildSalon,
    ),
    LoyaltyTemplate(
      id: 'rimberio_coffee',
      name: 'Rimberio Coffee',
      nameAr: 'قهوة ريمبيريو',
      category: 'cafe',
      previewColor: '#24408E',
      accentColor: '#FFFFFF',
      build: _buildRimberio,
    ),
    LoyaltyTemplate(
      id: 'liceria_bakery',
      name: 'Liceria Bakery',
      nameAr: 'مخبز ليسيريا',
      category: 'cafe',
      previewColor: '#F5ECDD',
      accentColor: '#2144A8',
      build: _buildLiceria,
    ),
    LoyaltyTemplate(
      id: 'green_leaves',
      name: 'Botanical Grove',
      nameAr: 'بستان نباتي',
      category: 'retail',
      previewColor: '#F7F1E3',
      accentColor: '#3F6B3A',
      build: _buildGreenLeaves,
    ),
    LoyaltyTemplate(
      id: 'escape_auto',
      name: 'Escape Auto Detailing',
      nameAr: 'تفصيل السيارات',
      category: 'other',
      previewColor: '#101010',
      accentColor: '#E8B86D',
      build: _buildEscapeAuto,
    ),
  ];

  static LoyaltyCardDesign _buildSalford() {
    final id = LoyaltyCardDesign.newId;
    const dir = 'assets/images/png/loyalty_templates/01-salford';
    const aspect = 0.59;
    return LoyaltyCardDesign(
      templateId: 'salford_ribbons',
      category: 'retail',
      backgroundColor: '#FBE2E5',
      backgroundImage: '$dir/background-vertical.png',
      aspectRatio: aspect,
      stamps: 9,
      stampShape: 'circle',
      stampColor: '#C44A65',
      stampBorderColor: '#00000000',
      unstampIcon: '$dir/stamp-dotted.png',
      layers: [
        _img(id, '$dir/ribbon-left.png',
            x: -0.1, y: -0.02, width: 0.46, height: 0.33),
        _img(id, '$dir/ribbon-right.png',
            x: 0.64, y: -0.02, width: 0.46, height: 0.33),
        _img(id, '$dir/bottom-wave.png',
            x: 0, y: 0.895, width: 1.0, height: 0.13, boxFit: 'fill', zIndex: 1),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'logo',
          text: 'Salford & Co.',
          fontFamily: 'poppins',
          fontSize: 0.03,
          color: '#8E2E48',
          x: 0.1,
          y: 0.105,
          width: 0.8,
          height: 0.05,
          zIndex: 3,
        ),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'title',
          text: 'LOYALTY CARD',
          fontFamily: 'playfair',
          fontSize: 0.068,
          color: '#1A1A1A',
          x: 0.06,
          y: 0.205,
          width: 0.88,
          height: 0.09,
          zIndex: 3,
          bold: true,
        ),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'subtitle',
          text: 'Complete The Following Stamp And Get 60% Discount!',
          fontFamily: 'lato',
          fontSize: 0.021,
          color: '#8E2E48',
          x: 0.1,
          y: 0.3,
          width: 0.8,
          height: 0.06,
          zIndex: 3,
        ),
        _grid(id, 9, x: 0.1, y: 0.4, width: 0.8, height: 0.42),
      ],
    );
  }

  static LoyaltyCardDesign _buildCoffeeShop() {
    final id = LoyaltyCardDesign.newId;
    const dir = 'assets/images/png/loyalty_templates/02-coffee-shop';
    const aspect = 0.57;
    return LoyaltyCardDesign(
      templateId: 'coffee_shop_mascot',
      category: 'cafe',
      backgroundColor: '#FAEEDF',
      backgroundImage: '$dir/background-vertical.png',
      aspectRatio: aspect,
      stamps: 8,
      stampShape: 'circle',
      stampColor: '#A66337',
      stampBorderColor: '#A66337',
      unstampIcon: '$dir/stamp-empty.png',
      layers: [
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'title',
          text: 'LOYALTY CARD',
          fontFamily: 'oswald',
          fontSize: 0.056,
          color: '#A66337',
          x: 0.06,
          y: 0.045,
          width: 0.88,
          height: 0.08,
          zIndex: 2,
          bold: true,
        ),
        _img(id, '$dir/coffee-mascot.png',
            x: 0.22, y: 0.135, width: 0.56, height: 0.2),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'logo',
          text: 'Coffee Shop',
          fontFamily: 'poppins',
          fontSize: 0.034,
          color: '#A66337',
          x: 0.1,
          y: 0.345,
          width: 0.8,
          height: 0.05,
          zIndex: 3,
        ),
        _grid(id, 8, x: 0.08, y: 0.42, width: 0.84, height: 0.2, cols: 4),
        _centeredImg(id, '$dir/stamp-free-coffee.png',
            cx: 0.08 + 0.84 * 0.875, cy: 0.42 + 0.2 * 0.75,
            w: 0.19, ratio: 1.0, aspect: aspect),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'subtitle',
          text: 'Collect the stamps and\nget free coffee',
          fontFamily: 'poppins',
          fontSize: 0.024,
          color: '#A66337',
          x: 0.1,
          y: 0.655,
          width: 0.8,
          height: 0.08,
          zIndex: 3,
          bold: true,
        ),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'partnerText',
          text: '@reallygreatsite',
          fontFamily: 'poppins',
          fontSize: 0.022,
          color: '#A66337',
          x: 0.1,
          y: 0.75,
          width: 0.8,
          height: 0.05,
          zIndex: 3,
        ),
      ],
    );
  }

  static LoyaltyCardDesign _buildSalon() {
    final id = LoyaltyCardDesign.newId;
    const dir = 'assets/images/png/loyalty_templates/03-salon';
    const aspect = 0.589;
    const gx = 0.14, gy = 0.44, gw = 0.72, gh = 0.4;
    DesignLayer number(String file, int row, int col, double w, double ratio) {
      final cx = gx + gw * (col + 0.5) / 2;
      final cy = gy + gh * (row + 0.5) / 3;
      return _centeredImg(id, '$dir/$file',
          cx: cx, cy: cy, w: w, ratio: ratio, aspect: aspect, zIndex: 4);
    }

    return LoyaltyCardDesign(
      templateId: 'salon_sixth_free',
      category: 'salon',
      backgroundColor: '#F7CDD2',
      backgroundImage: '$dir/background-vertical.png',
      aspectRatio: aspect,
      stamps: 6,
      stampShape: 'circle',
      stampColor: '#A6314A',
      stampBorderColor: '#A6314A',
      unstampIcon: '$dir/stamp-empty.png',
      layers: [
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'title',
          text: 'Loyalty Card',
          fontFamily: 'great_vibes',
          fontSize: 0.088,
          color: '#A6314A',
          x: 0.06,
          y: 0.11,
          width: 0.88,
          height: 0.12,
          zIndex: 2,
        ),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'subtitle',
          text: 'THANK YOU FOR BEING A LOYAL CUSTOMER! '
              'SAVE THIS CARD AND GET YOUR 6TH CUT FOR FREE.',
          fontFamily: 'space_grotesk',
          fontSize: 0.021,
          color: '#A6314A',
          x: 0.14,
          y: 0.27,
          width: 0.72,
          height: 0.14,
          zIndex: 3,
        ),
        _grid(id, 6, x: gx, y: gy, width: gw, height: gh, cols: 2),
        number('number-1.png', 0, 0, 0.055, 0.393),
        number('number-2.png', 0, 1, 0.07, 0.593),
        number('number-3.png', 1, 0, 0.065, 0.5),
        number('number-4.png', 1, 1, 0.065, 0.5),
        number('number-5.png', 2, 0, 0.06, 0.45),
        number('number-free.png', 2, 1, 0.12, 1.102),
      ],
    );
  }

  static LoyaltyCardDesign _buildRimberio() {
    final id = LoyaltyCardDesign.newId;
    const dir = 'assets/images/png/loyalty_templates/04-rimberio';
    const aspect = 0.572;
    const gx = 0.08, gy = 0.3, gw = 0.84, gh = 0.33;
    return LoyaltyCardDesign(
      templateId: 'rimberio_coffee',
      category: 'cafe',
      backgroundColor: '#24408E',
      backgroundImage: '$dir/background-vertical.png',
      aspectRatio: aspect,
      stamps: 10,
      stampShape: 'circle',
      stampColor: '#FFFFFF',
      stampBorderColor: '#FFFFFF',
      unstampIcon: '$dir/stamp-empty.png',
      layers: [
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'title',
          text: 'BUY 9 AND GET',
          fontFamily: 'oswald',
          fontSize: 0.042,
          color: '#FFFFFF',
          x: 0.06,
          y: 0.045,
          width: 0.88,
          height: 0.06,
          zIndex: 2,
        ),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'subtitle',
          text: '1 FREE',
          fontFamily: 'oswald',
          fontSize: 0.064,
          color: '#FFFFFF',
          x: 0.06,
          y: 0.11,
          width: 0.88,
          height: 0.08,
          zIndex: 2,
          bold: true,
        ),
        _grid(id, 10, x: gx, y: gy, width: gw, height: gh,
            cols: 4, staggered: true),
        _centeredImg(id, '$dir/cup-icon.png',
            cx: gx + gw * 0.25, cy: gy + gh * (0.5 / 3),
            w: 0.16, ratio: 1.331, aspect: aspect),
        _centeredImg(id, '$dir/stamp-free.png',
            cx: gx + gw * 0.75, cy: gy + gh * (2.5 / 3),
            w: 0.19, ratio: 1.028, aspect: aspect),
        _img(id, '$dir/pouring-coffee.png',
            x: 0.34, y: 0.66, width: 0.5, height: 0.22),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'logo',
          text: 'RIMBERIO COFFEE',
          fontFamily: 'oswald',
          fontSize: 0.034,
          color: '#FFFFFF',
          x: 0.06,
          y: 0.9,
          width: 0.88,
          height: 0.05,
          zIndex: 4,
          bold: true,
        ),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'partnerText',
          text: '123 Anywhere St., Any City, ST 12345',
          fontFamily: 'roboto',
          fontSize: 0.019,
          color: '#CBD6EE',
          x: 0.06,
          y: 0.945,
          width: 0.88,
          height: 0.04,
          zIndex: 4,
        ),
      ],
    );
  }

  static LoyaltyCardDesign _buildLiceria() {
    final id = LoyaltyCardDesign.newId;
    const dir = 'assets/images/png/loyalty_templates/05-liceria';
    const aspect = 0.571;
    const gx = 0.14, gy = 0.38, gw = 0.72, gh = 0.3;
    return LoyaltyCardDesign(
      templateId: 'liceria_bakery',
      category: 'cafe',
      backgroundColor: '#F5ECDD',
      backgroundImage: '$dir/background-vertical.png',
      aspectRatio: aspect,
      stamps: 8,
      stampShape: 'circle',
      stampColor: '#2144A8',
      stampBorderColor: '#2144A8',
      unstampIcon: '$dir/stamp-empty.png',
      layers: [
        _img(id, '$dir/muffin-left.png',
            x: -0.07, y: -0.01, width: 0.3, height: 0.16),
        _img(id, '$dir/croissant-top.png',
            x: 0.72, y: -0.02, width: 0.36, height: 0.19),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'logo',
          text: 'Liceria Bakery',
          fontFamily: 'parisienne',
          fontSize: 0.054,
          color: '#2144A8',
          x: 0.1,
          y: 0.195,
          width: 0.8,
          height: 0.07,
          zIndex: 3,
        ),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'title',
          text: 'LOYALTY CARD',
          fontFamily: 'montserrat',
          fontSize: 0.042,
          color: '#2144A8',
          x: 0.1,
          y: 0.26,
          width: 0.8,
          height: 0.06,
          zIndex: 3,
          bold: true,
        ),
        _grid(id, 8, x: gx, y: gy, width: gw, height: gh,
            cols: 3, staggered: true, staggerStartFull: true),
        _centeredImg(id, '$dir/stamp-croissant.png',
            cx: gx + gw * (0.5 / 3), cy: gy + gh * (0.5 / 3),
            w: 0.16, ratio: 0.987, aspect: aspect),
        _centeredImg(id, '$dir/stamp-croissant.png',
            cx: gx + gw * (1.5 / 3), cy: gy + gh * (0.5 / 3),
            w: 0.16, ratio: 0.987, aspect: aspect),
        _centeredImg(id, '$dir/star.png',
            cx: 0.04, cy: gy + gh * 0.5, w: 0.055, ratio: 1.057, aspect: aspect),
        _centeredImg(id, '$dir/star.png',
            cx: 0.96, cy: gy + gh * 0.5, w: 0.055, ratio: 1.057, aspect: aspect),
        _centeredImg(id, '$dir/stamp-free-bread.png',
            cx: gx + gw * (2.5 / 3), cy: gy + gh * (2.5 / 3),
            w: 0.2, ratio: 0.981, aspect: aspect),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'subtitle',
          text: 'EXP DECEMBER, 31-2025',
          fontFamily: 'roboto',
          fontSize: 0.021,
          color: '#2144A8',
          x: 0.1,
          y: 0.735,
          width: 0.8,
          height: 0.05,
          zIndex: 3,
          bold: true,
        ),
        _img(id, '$dir/croissant-bottom.png',
            x: -0.08, y: 0.86, width: 0.34, height: 0.19),
        _img(id, '$dir/muffin-right.png',
            x: 0.74, y: 0.87, width: 0.3, height: 0.16),
      ],
    );
  }

  static LoyaltyCardDesign _buildGreenLeaves() {
    final id = LoyaltyCardDesign.newId;
    const dir = 'assets/images/png/loyalty_templates/06-green-leaves';
    const aspect = 0.588;
    const gx = 0.08, gy = 0.42, gw = 0.84, gh = 0.33;
    return LoyaltyCardDesign(
      templateId: 'green_leaves',
      category: 'retail',
      backgroundColor: '#F7F1E3',
      backgroundImage: '$dir/background-vertical.png',
      aspectRatio: aspect,
      stamps: 10,
      stampShape: 'circle',
      stampColor: '#A8BA96',
      stampBorderColor: '#A8BA96',
      unstampIcon: '$dir/stamp-empty.png',
      layers: [
        _img(id, '$dir/leaves-top-left.png',
            x: -0.08, y: -0.01, width: 0.4, height: 0.22),
        _img(id, '$dir/leaves-top-right.png',
            x: 0.68, y: -0.01, width: 0.4, height: 0.22),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'title',
          text: 'Loyalty Card',
          fontFamily: 'great_vibes',
          fontSize: 0.07,
          color: '#3F6B3A',
          x: 0.1,
          y: 0.165,
          width: 0.8,
          height: 0.1,
          zIndex: 3,
        ),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'subtitle',
          text: 'Enjoy 10 purchase,\nyou will get 50% discount',
          fontFamily: 'lato',
          fontSize: 0.025,
          color: '#3F6B3A',
          x: 0.1,
          y: 0.27,
          width: 0.8,
          height: 0.08,
          zIndex: 3,
        ),
        _grid(id, 10, x: gx, y: gy, width: gw, height: gh,
            cols: 4, staggered: true),
        _centeredImg(id, '$dir/stamp-50-percent.png',
            cx: gx + gw * 0.75, cy: gy + gh * (2.5 / 3),
            w: 0.2, ratio: 1.012, aspect: aspect),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'partnerText',
          text: 'www.reallygreatsite.com',
          fontFamily: 'lato',
          fontSize: 0.022,
          color: '#3F6B3A',
          x: 0.1,
          y: 0.805,
          width: 0.8,
          height: 0.05,
          zIndex: 3,
        ),
        _img(id, '$dir/leaves-bottom-left.png',
            x: -0.1, y: 0.82, width: 0.42, height: 0.22),
        _img(id, '$dir/leaves-bottom-right.png',
            x: 0.7, y: 0.85, width: 0.4, height: 0.2),
      ],
    );
  }

  static LoyaltyCardDesign _buildEscapeAuto() {
    final id = LoyaltyCardDesign.newId;
    const dir = 'assets/images/png/loyalty_templates/07-escape-auto';
    const aspect = 0.579;
    return LoyaltyCardDesign(
      templateId: 'escape_auto',
      category: 'other',
      backgroundColor: '#101010',
      backgroundImage: '$dir/background-vertical.png',
      aspectRatio: aspect,
      stamps: 8,
      stampShape: 'circle',
      stampColor: '#E8B86D',
      stampBorderColor: '#E8B86D',
      stampIcon: '$dir/stamp-gold.png',
      layers: [
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'title',
          text: 'LOYALTY CARD',
          fontFamily: 'oswald',
          fontSize: 0.05,
          color: '#FFFFFF',
          x: 0.06,
          y: 0.035,
          width: 0.88,
          height: 0.07,
          zIndex: 2,
          bold: true,
        ),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'subtitle',
          text: 'wash your car 8 time, get 1 car wash free!',
          fontFamily: 'poppins',
          fontSize: 0.021,
          color: '#E8B86D',
          x: 0.06,
          y: 0.105,
          width: 0.88,
          height: 0.06,
          zIndex: 2,
          bold: true,
        ),
        _img(id, '$dir/car-with-paint-splash.png',
            x: 0.03, y: 0.165, width: 0.94, height: 0.36),
        _grid(id, 8, x: 0.08, y: 0.55, width: 0.84, height: 0.23, cols: 4),
        DesignLayer(
          id: id(),
          type: DesignLayerType.shape,
          shape: 'line',
          x: 0.08,
          y: 0.805,
          width: 0.84,
          height: 0.004,
          color: '#E8B86D',
          zIndex: 4,
        ),
        _img(id, '$dir/logo-car-wash.png',
            x: 0.08, y: 0.825, width: 0.11, height: 0.052, zIndex: 4),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'logo',
          text: 'ESCAPE\nAUTO DETAILING',
          fontFamily: 'oswald',
          fontSize: 0.02,
          color: '#E8B86D',
          align: DesignTextAlign.left,
          x: 0.23,
          y: 0.815,
          width: 0.69,
          height: 0.06,
          zIndex: 4,
          bold: true,
        ),
        _centeredImg(id, '$dir/icon-phone.png',
            cx: 0.13, cy: 0.9, w: 0.026, ratio: 1.0, aspect: aspect, zIndex: 4),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'partnerText',
          text: '123-456-7890',
          fontFamily: 'roboto',
          fontSize: 0.018,
          color: '#CFCFCF',
          align: DesignTextAlign.left,
          x: 0.17,
          y: 0.89,
          width: 0.6,
          height: 0.026,
          zIndex: 4,
        ),
        _centeredImg(id, '$dir/icon-location.png',
            cx: 0.13, cy: 0.935, w: 0.026, ratio: 1.029, aspect: aspect, zIndex: 4),
        DesignLayer(
          id: id(),
          type: DesignLayerType.text,
          fieldKey: 'address',
          text: '123 Anywhere St., Any City',
          fontFamily: 'roboto',
          fontSize: 0.018,
          color: '#CFCFCF',
          align: DesignTextAlign.left,
          x: 0.17,
          y: 0.925,
          width: 0.7,
          height: 0.026,
          zIndex: 4,
        ),
      ],
    );
  }
}

class LoyaltyTemplate {
  final String id;
  final String name;
  final String nameAr;
  final String category;
  final String previewColor;
  final String accentColor;
  final LoyaltyCardDesign Function() build;

  const LoyaltyTemplate({
    required this.id,
    required this.name,
    this.nameAr = '',
    required this.category,
    required this.previewColor,
    required this.accentColor,
    required this.build,
  });

  String displayName(bool preferAr) =>
      preferAr && nameAr.isNotEmpty ? nameAr : name;
}
