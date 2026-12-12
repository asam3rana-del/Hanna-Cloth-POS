import '../models/cloth.dart';
import '../models/product.dart';
import 'app_database.dart';
import 'product_repository.dart';

/// Cloth designs: har rang ek alag product (apna barcode, apna stock) — is liye Sale, Purchase,
/// Return, Stock, Sync aur Backup sab pehle jaise chalte hain. Design ki maloomat product ke `searchTag`
/// mein ([ClothTag]) rehti hai, jo pehle se cloud sync aur backup mein jata hai — alag table / migration nahi.
///
/// Suit: unit "suit" (ginti). Fabric (than): unit "gaz" / "meter" — fractional (2.5 gaz) bikta hai.
class ClothRepository {
  ClothRepository._();
  static final ClothRepository instance = ClothRepository._();

  /// Saare cloth variants (jin products ka tag `cloth|` se shuru).
  Future<List<ClothVariant>> variants() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('products', where: 'searchTag LIKE ?', whereArgs: ['${ClothTag.prefix}%']);
    return [
      for (final r in rows)
        if (ClothVariant.fromProduct(Product.fromMap(r)) case final v?) v,
    ];
  }

  Future<List<ClothArticle>> articles() async => groupClothArticles(await variants());

  Future<ClothArticle?> article(String key) async {
    for (final a in await articles()) {
      if (a.key == key) return a;
    }
    return null;
  }

  /// Naya design: har rang ka product. [opening] = color -> stock (suits ya gaz / meter; khali = 0).
  /// Wapas: kitne naye rang bane (jo pehle se maujood the wo chhor diye).
  Future<int> createArticle(ClothArticleDraft d, {Map<String, double> opening = const {}}) async {
    final existing = {for (final v in await variants()) if (v.articleKey == d.key) v.color};
    final used = await _allBarcodes();
    var made = 0;
    for (final color in d.colors) {
      if (existing.contains(color)) continue;
      final code = _newBarcode(used);
      used.add(code);
      final qty = opening[color] ?? 0;
      final p = Product(
        barcode: code,
        name: clothVariantName(d.design, color, brand: d.brand),
        category: d.category.isNotEmpty ? d.category : (d.fabric.isNotEmpty ? d.fabric : ClothKind.english(d.kind)),
        cost: d.cost,
        salePrice: d.salePrice,
        wholesalePrice: d.wholesalePrice,
        stock: qty,
        openingStock: qty,
        reorderLevel: d.reorderLevel,
        unit: d.productUnit,
        searchTag: ClothTag.build(
          design: d.design,
          color: color,
          kind: d.kind,
          brand: d.brand,
          fabric: d.fabric,
          pieces: d.isFabric ? '' : d.pieces,
          thanLength: d.isFabric ? d.thanLength : 0,
        ),
      );
      await ProductRepository.instance.upsert(p, isNew: true);
      made++;
    }
    return made;
  }

  /// Design ke saare rangon ka rate ek saath (0 / null = na badlo).
  Future<int> updatePrices(ClothArticle a,
      {double? cost, double? salePrice, double? wholesalePrice, double? reorderLevel}) async {
    var n = 0;
    for (final v in a.variants) {
      final cur = await ProductRepository.instance.find(v.product.barcode);
      if (cur == null) continue;
      final next = cur.copyWith(
        cost: (cost != null && cost > 0) ? cost : cur.cost,
        salePrice: (salePrice != null && salePrice > 0) ? salePrice : cur.salePrice,
        wholesalePrice: (wholesalePrice != null && wholesalePrice >= 0) ? wholesalePrice : cur.wholesalePrice,
        reorderLevel: (reorderLevel != null && reorderLevel >= 0) ? reorderLevel : cur.reorderLevel,
      );
      await ProductRepository.instance.upsert(next);
      n++;
    }
    return n;
  }

  Future<Set<String>> _allBarcodes() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('products', columns: ['barcode']);
    return {for (final r in rows) '${r['barcode']}'};
  }

  int _seq = 0;

  /// Chhota, scan-friendly barcode: C + waqt ke 8 hindse + 2 hindse ginti (jaise C4821930712).
  /// Is device par maujood barcode se kabhi nahi takrata.
  String _newBarcode(Set<String> used) {
    var t = DateTime.now().millisecondsSinceEpoch ~/ 10;
    while (true) {
      _seq = (_seq + 1) % 100;
      final code = 'C${(t % 100000000).toString().padLeft(8, '0')}${_seq.toString().padLeft(2, '0')}';
      if (!used.contains(code)) return code;
      if (_seq == 99) t++;
    }
  }
}
