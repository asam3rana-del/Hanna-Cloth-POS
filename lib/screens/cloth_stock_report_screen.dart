import 'package:flutter/material.dart';

import '../db/cloth_repository.dart';
import '../models/cloth.dart';
import '../services/session.dart';
import '../theme/theme_manager.dart';
import '../utils/loc.dart';
import 'cloth_article_screen.dart';

/// Cloth stock report: (1) kaunse design ke kaunse rang khatam / kam hain — mangwane ki list,
/// (2) kapre (Lawn, Cotton…) ke hisaab se kul suits / gaz / meter aur maal ki qeemat.
class ClothStockReportScreen extends StatefulWidget {
  const ClothStockReportScreen({super.key});

  @override
  State<ClothStockReportScreen> createState() => _ClothStockReportScreenState();
}

class _ClothStockReportScreenState extends State<ClothStockReportScreen> {
  List<ClothArticle>? _all;
  String _kind = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final v = await ClothRepository.instance.articles();
    if (mounted) setState(() => _all = v);
  }

  @override
  Widget build(BuildContext context) {
    final p = ThemeManager.palette;
    final all = _all;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: p.bg,
        appBar: AppBar(
          backgroundColor: p.navy,
          foregroundColor: Colors.white,
          title: Text(Loc.t('Cloth Stock Report', 'کپڑا سٹاک رپورٹ')),
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: Loc.t('To order', 'منگوانا ہے')),
              Tab(text: Loc.t('By fabric', 'کپڑے وار')),
            ],
          ),
        ),
        body: all == null
            ? const Center(child: CircularProgressIndicator())
            : Column(children: [
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                    children: [
                      for (final k in ['', ...ClothKind.all])
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: ChoiceChip(
                            label: Text(k.isEmpty ? Loc.t('All', 'سب') : Loc.t(ClothKind.english(k), ClothKind.urdu(k))),
                            selected: _kind == k,
                            onSelected: (_) => setState(() => _kind = k),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(children: [
                    _toOrder(p, all.where((a) => _kind.isEmpty || a.kind == _kind).toList()),
                    _byFabric(p, all.where((a) => _kind.isEmpty || a.kind == _kind).toList()),
                  ]),
                ),
              ]),
      ),
    );
  }

  Widget _toOrder(AppPalette p, List<ClothArticle> list) {
    final articles = list.where((a) => a.outOfStock.isNotEmpty || a.low.isNotEmpty).toList()
      ..sort((a, b) => b.outOfStock.length.compareTo(a.outOfStock.length));
    if (articles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
              list.isEmpty
                  ? Loc.t('No designs yet', 'ابھی کوئی ڈیزائن نہیں')
                  : Loc.t('All colors are in stock 👍', 'سب رنگ موجود ہیں 👍'),
              textAlign: TextAlign.center,
              style: TextStyle(color: p.textMuted)),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.fromLTRB(12, 6, 12, 24), children: [
        for (final a in articles)
          Card(
            color: p.cardWhite,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: p.border)),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () async {
                await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ClothArticleScreen(articleKey: a.key)));
                _load();
              },
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(a.title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: p.textDark)),
                  if (a.subtitle.isNotEmpty)
                    Text(a.subtitle, style: TextStyle(fontSize: 12, color: p.textMuted)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    for (final v in [...a.outOfStock, ...a.low]) _chip(p, v),
                  ]),
                ]),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _chip(AppPalette p, ClothVariant v) {
    final c = v.isOut ? p.red : p.amber;
    final label = [
      v.color.isEmpty ? '—' : v.color,
      if (!v.isOut) '(${fmtQty(v.stock)} ${v.unit})',
    ].join(' ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.5)),
      ),
      child: Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c)),
    );
  }

  Widget _byFabric(AppPalette p, List<ClothArticle> list) {
    final rows = totalsByFabric(list);
    if (rows.isEmpty) {
      return Center(child: Text(Loc.t('No designs yet', 'ابھی کوئی ڈیزائن نہیں'), style: TextStyle(color: p.textMuted)));
    }
    final showValue = Session.isAdminOrManager;
    final maxValue = rows.fold(0.0, (a, r) => r.value > a ? r.value : a);
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.fromLTRB(12, 6, 12, 24), children: [
        for (final r in rows)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: p.cardWhite, borderRadius: BorderRadius.circular(14), border: Border.all(color: p.border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(r.fabric, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: p.textDark)),
                ),
                Text(Loc.t('${r.designs} design(s)', '${r.designs} ڈیزائن'), style: TextStyle(fontSize: 12, color: p.textMuted)),
              ]),
              const SizedBox(height: 6),
              Wrap(spacing: 14, runSpacing: 4, children: [
                if (r.suits > 0) _fig(p, '${fmtQty(r.suits)} ${Loc.t('suits', 'سوٹ')}'),
                if (r.gaz > 0) _fig(p, '${fmtQty(r.gaz)} ${Loc.t('gaz', 'گز')}'),
                if (r.meter > 0) _fig(p, '${fmtQty(r.meter)} ${Loc.t('meter', 'میٹر')}'),
                if (r.suits <= 0 && r.gaz <= 0 && r.meter <= 0)
                  Text(Loc.t('Finished', 'ختم'), style: TextStyle(fontWeight: FontWeight.w800, color: p.red)),
              ]),
              if (showValue) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: maxValue <= 0 ? 0 : r.value / maxValue,
                    minHeight: 8,
                    backgroundColor: p.fieldFill,
                    color: p.teal,
                  ),
                ),
                const SizedBox(height: 4),
                Text('${Loc.t('Value at cost', 'لاگت پر مالیت')}: Rs ${fmtQty(r.value.roundToDouble())}',
                    style: TextStyle(fontSize: 12, color: p.textMuted)),
              ],
            ]),
          ),
      ]),
    );
  }

  Widget _fig(AppPalette p, String t) =>
      Text(t, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: p.teal));
}
