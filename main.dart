import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'config/app_config.dart';
import 'models/product.dart';
import 'services/api.dart';

const green = Color(0xFF39FF14);
const blue = Color(0xFF168BFF);
const bg = Color(0xFF070B12);
const panel = Color(0xFF111925);

void main() => runApp(const IcemanStore());

class IcemanStore extends StatelessWidget {
  const IcemanStore({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: AppConfig.storeName, debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: green, brightness: Brightness.dark),
      useMaterial3: true),
    home: const StoreHome(),
  );
}

class StoreHome extends StatefulWidget {
  const StoreHome({super.key});
  @override State<StoreHome> createState() => _StoreHomeState();
}
class _StoreHomeState extends State<StoreHome> {
  final api = StoreApi();
  final search = TextEditingController();
  String category = '';
  bool loading = true;
  String? error;
  List<Product> products = [];
  final List<Product> cart = [];

  final categories = const ['All', 'Android Apps', 'URLs & Domains', 'Scripts',
    'Source Code', 'Cybersecurity', 'eFootball', 'AI Tools'];

  @override void initState() { super.initState(); load(); }
  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      final result = await api.products(category: category, search: search.text.trim());
      if (mounted) setState(() { products = result; loading = false; });
    } catch (e) {
      if (mounted) setState(() { error = e.toString(); loading = false; });
    }
  }

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('ICEMAN', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
      actions: [
        IconButton(onPressed: () => showCart(context), icon: Badge(
          label: Text('${cart.length}'), child: const Icon(Icons.shopping_bag_outlined))),
        IconButton(onPressed: () => support(), icon: const Icon(Icons.support_agent, color: blue)),
      ],
    ),
    body: RefreshIndicator(onRefresh: load, child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(colors: [Color(0xFF0B251A), Color(0xFF0B1830)],
              begin: Alignment.topLeft, end: Alignment.bottomRight),
            border: Border.all(color: green.withOpacity(.7)),
            boxShadow: [BoxShadow(color: green.withOpacity(.12), blurRadius: 24)],
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('DIGITAL PRODUCTS. ONE STORE.', style: TextStyle(color: green, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text('Level up your digital world.', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
            SizedBox(height: 8),
            Text('Apps • URLs • Scripts • Gaming • Cybersecurity'),
          ]),
        ),
        const SizedBox(height: 18),
        TextField(controller: search, onSubmitted: (_) => load(),
          decoration: InputDecoration(hintText: 'Search products...', prefixIcon: const Icon(Icons.search),
            filled: true, fillColor: panel, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none))),
        const SizedBox(height: 12),
        SizedBox(height: 42, child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final c in categories) Padding(padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(label: Text(c), selected: (c == 'All' && category.isEmpty) || c == category,
              selectedColor: green.withOpacity(.2), onSelected: (_) {
                setState(() => category = c == 'All' ? '' : c); load();
              })),
        ])),
        const SizedBox(height: 18),
        Row(children: [const Text('FEATURED PRODUCTS', style: TextStyle(color: blue, fontWeight: FontWeight.w900)),
          const Spacer(), Text('${products.length} items', style: const TextStyle(color: Colors.white54))]),
        const SizedBox(height: 12),
        if (loading) const Center(child: Padding(padding: EdgeInsets.all(30), child: CircularProgressIndicator(color: green))),
        if (error != null) Card(color: panel, child: Padding(padding: const EdgeInsets.all(16),
          child: Column(children: [Text(error!, textAlign: TextAlign.center),
            const SizedBox(height: 8), OutlinedButton(onPressed: load, child: const Text('Retry'))]))),
        if (!loading && error == null && products.isEmpty)
          const Card(color: panel, child: Padding(padding: EdgeInsets.all(22),
            child: Text('No products yet. Please check back soon.', textAlign: TextAlign.center))),
        for (final p in products) ProductTile(product: p, onTap: () => showProduct(p)),
        const SizedBox(height: 18),
        const Card(color: panel, child: ListTile(leading: Icon(Icons.verified_user, color: green),
          title: Text('Secure digital checkout'), subtitle: Text('Orders are released only after payment verification.'))),
      ],
    )),
    floatingActionButton: FloatingActionButton.extended(
      backgroundColor: green, foregroundColor: Colors.black,
      onPressed: () => showAiInfo(context), icon: const Icon(Icons.auto_awesome),
      label: const Text('AI ASSISTANT', style: TextStyle(fontWeight: FontWeight.bold))),
  );

  void showProduct(Product p) => showModalBottomSheet(context: context, isScrollControlled: true,
    backgroundColor: panel, builder: (_) => Padding(padding: const EdgeInsets.all(22),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(p.name, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8), Text(p.description),
        const SizedBox(height: 12), Text('GH₵ ${p.price.toStringAsFixed(2)}',
          style: const TextStyle(color: green, fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16), SizedBox(width: double.infinity,
          child: FilledButton(onPressed: () { setState(() => cart.add(p)); Navigator.pop(context); },
            child: const Text('ADD TO CART'))),
      ])));

  void showCart(BuildContext context) => showModalBottomSheet(context: context, backgroundColor: panel,
    isScrollControlled: true, builder: (_) => StatefulBuilder(builder: (context, setSheet) {
      final total = cart.fold<double>(0, (v, p) => v + p.price);
      return Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('YOUR CART', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: green)),
          if (cart.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Text('Your cart is empty.')),
          for (final p in cart) ListTile(title: Text(p.name), trailing: Text('GH₵ ${p.price.toStringAsFixed(2)}')),
          const Divider(), Text('Total: GH₵ ${total.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 12),
          const Text('Checkout creates an order. Payment must be verified by the store before digital delivery.',
            style: TextStyle(color: Colors.white60)),
        ]));
    }));

  Future<void> support() async {
    final uri = Uri.parse('https://wa.me/${AppConfig.supportNumber.replaceAll('+', '')}');
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class ProductTile extends StatelessWidget {
  final Product product; final VoidCallback onTap;
  const ProductTile({super.key, required this.product, required this.onTap});
  @override Widget build(BuildContext context) => Card(
    color: panel, margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17),
      side: BorderSide(color: green.withOpacity(.22))),
    child: ListTile(onTap: onTap, leading: const CircleAvatar(backgroundColor: Color(0xFF10251C),
      child: Icon(Icons.widgets_outlined, color: green)),
      title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(product.category),
      trailing: Text('GH₵ ${product.price.toStringAsFixed(2)}',
        style: const TextStyle(color: green, fontWeight: FontWeight.w900))));
}

void showAiInfo(BuildContext context) => showDialog(context: context, builder: (_) => AlertDialog(
  backgroundColor: panel, title: const Text('ICEMAN AI ASSISTANT'),
  content: const Text('The AI assistant will be connected after the store owner adds a secure server-side AI API key.'),
  actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('CLOSE'))]));
