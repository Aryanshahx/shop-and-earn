import 'package:material_ui/material_ui.dart';

void main() => runApp(const ShopAndEarnApp());

const Color ink = Color(0xFF14221D);
const Color leaf = Color(0xFF167B54);
const Color mint = Color(0xFFDDF6E9);
const Color canvas = Color(0xFFF6F8F5);

class Deal {
  const Deal({
    required this.shop,
    required this.title,
    required this.cashback,
    required this.category,
    required this.initial,
    required this.color,
  });

  final String shop;
  final String title;
  final String cashback;
  final String category;
  final String initial;
  final Color color;
}

const List<Deal> demoDeals = <Deal>[
  Deal(
    shop: 'Myntra',
    title: 'Refresh your everyday style',
    cashback: 'Up to 8% cashback*',
    category: 'Fashion',
    initial: 'M',
    color: Color(0xFFFFE4EB),
  ),
  Deal(
    shop: 'Flipkart',
    title: 'Tech picks at smart prices',
    cashback: 'Up to 5% cashback*',
    category: 'Electronics',
    initial: 'F',
    color: Color(0xFFFFE9C7),
  ),
  Deal(
    shop: 'AJIO',
    title: 'New season. Better deals.',
    cashback: 'Up to 10% cashback*',
    category: 'Fashion',
    initial: 'A',
    color: Color(0xFFE9E0FF),
  ),
  Deal(
    shop: 'Tata CLiQ',
    title: "Find something you'll love",
    cashback: 'Up to 6% cashback*',
    category: 'Lifestyle',
    initial: 'T',
    color: Color(0xFFDDF2F5),
  ),
  Deal(
    shop: 'Nykaa',
    title: 'Beauty favourites, picked for you',
    cashback: 'Up to 7% cashback*',
    category: 'Beauty',
    initial: 'N',
    color: Color(0xFFFFE2DD),
  ),
];

class ShopAndEarnApp extends StatefulWidget {
  const ShopAndEarnApp({super.key});

  @override
  State<ShopAndEarnApp> createState() => _ShopAndEarnAppState();
}

class _ShopAndEarnAppState extends State<ShopAndEarnApp> {
  int _tab = 0;
  String _query = '';
  String _category = 'All';
  final Set<String> _savedShops = <String>{};

  void _toggleSaved(String shop) {
    setState(() {
      if (!_savedShops.add(shop)) _savedShops.remove(shop);
    });
  }

  void _showDemoMessage() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Demo offer only. Live affiliate tracking is not connected yet.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: leaf, brightness: Brightness.light),
      scaffoldBackgroundColor: canvas,
      fontFamily: 'Roboto',
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shop and Earn',
      theme: theme,
      home: Scaffold(
        backgroundColor: canvas,
        body: SafeArea(child: _buildCurrentTab()),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (int index) => setState(() => _tab = index),
          backgroundColor: Colors.white,
          destinations: const <NavigationDestination>[
            NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Discover'),
            NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Saved'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentTab() {
    if (_tab == 1) {
      return SavedScreen(
        deals: demoDeals.where((Deal deal) => _savedShops.contains(deal.shop)).toList(),
        savedShops: _savedShops,
        onSave: _toggleSaved,
        onShop: _showDemoMessage,
      );
    }
    if (_tab == 2) return const ProfileScreen();
    return DiscoverScreen(
      query: _query,
      category: _category,
      savedShops: _savedShops,
      onQueryChanged: (String value) => setState(() => _query = value),
      onCategoryChanged: (String value) => setState(() => _category = value),
      onSave: _toggleSaved,
      onShop: _showDemoMessage,
    );
  }
}

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({
    required this.query,
    required this.category,
    required this.savedShops,
    required this.onQueryChanged,
    required this.onCategoryChanged,
    required this.onSave,
    required this.onShop,
    super.key,
  });

  final String query;
  final String category;
  final Set<String> savedShops;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onSave;
  final VoidCallback onShop;

  @override
  Widget build(BuildContext context) {
    const List<String> categories = <String>['All', 'Fashion', 'Electronics', 'Beauty', 'Lifestyle'];
    final List<Deal> deals = demoDeals.where((Deal deal) {
      final bool categoryMatches = category == 'All' || deal.category == category;
      final String search = query.trim().toLowerCase();
      final bool queryMatches = search.isEmpty ||
          deal.shop.toLowerCase().contains(search) ||
          deal.title.toLowerCase().contains(search) ||
          deal.category.toLowerCase().contains(search);
      return categoryMatches && queryMatches;
    }).toList();

    return CustomScrollView(
      key: const PageStorageKey<String>('discover'),
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              const _Header(),
              const SizedBox(height: 18),
              const _HeroCard(),
              const SizedBox(height: 18),
              TextField(
                onChanged: onQueryChanged,
                decoration: InputDecoration(
                  hintText: 'Search shops or deals',
                  prefixIcon: const Icon(Icons.search, color: leaf),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final String item = categories[index];
                    return ChoiceChip(
                      label: Text(item),
                      selected: category == item,
                      onSelected: (_) => onCategoryChanged(item),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: <Widget>[
                  const Expanded(child: Text('Popular stores', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: ink))),
                  Text('DEMO OFFERS', style: TextStyle(fontSize: 10, letterSpacing: 1.1, fontWeight: FontWeight.w800, color: leaf)),
                ],
              ),
              const SizedBox(height: 12),
              if (deals.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 26),
                  child: Center(child: Text('No deals match that search yet.', style: TextStyle(color: Colors.black54))),
                )
              else
                ...deals.map((Deal deal) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DealCard(
                        deal: deal,
                        isSaved: savedShops.contains(deal.shop),
                        onSave: () => onSave(deal.shop),
                        onShop: onShop,
                      ),
                    )),
              const SizedBox(height: 2),
              const Text(
                '*Example rates only, not live offers. Actual rewards depend on merchant terms and confirmed tracking.',
                style: TextStyle(fontSize: 11, color: Colors.black54, height: 1.45),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) => Row(
        children: <Widget>[
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('SHOP AND EARN', style: TextStyle(color: leaf, fontWeight: FontWeight.w800, letterSpacing: 1.8, fontSize: 11)),
                SizedBox(height: 4),
                Text('Good finds. Extra back.', style: TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 22)),
              ],
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.92, end: 1.06),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeInOut,
            builder: (BuildContext context, double scale, Widget? child) => Transform.scale(scale: scale, child: child),
            child: Container(
              height: 48,
              width: 48,
              decoration: const BoxDecoration(color: mint, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const Text('+₹', style: TextStyle(color: leaf, fontWeight: FontWeight.w900, fontSize: 18)),
            ),
          ),
        ],
      );
}

class _HeroCard extends StatefulWidget {
  const _HeroCard();

  @override
  State<_HeroCard> createState() => _HeroCardState();
}

class _HeroCardState extends State<_HeroCard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          final double lift = 5 * Curves.easeInOut.transform(_controller.value);
          return Transform.translate(offset: Offset(0, -lift), child: child);
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(27),
            gradient: const LinearGradient(colors: <Color>[Color(0xFF168357), Color(0xFF0E5940)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            boxShadow: <BoxShadow>[BoxShadow(color: Color(0x2E167B54), blurRadius: 20, offset: const Offset(0, 9))],
          ),
          child: Stack(
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(right: 62),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('A little more from every purchase', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
                    SizedBox(height: 9),
                    Text('Shop what you love.\nEarn when it tracks.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24, height: 1.18)),
                    SizedBox(height: 14),
                    Row(children: <Widget>[Text("Browse today's picks", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)), SizedBox(width: 5), Icon(Icons.arrow_forward, size: 17, color: Colors.white)]),
                  ],
                ),
              ),
              Positioned(
                right: 0,
                top: 14,
                child: Opacity(opacity: 0.18, child: Text('₹', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 68))),
              ),
            ],
          ),
        ),
      );
}

class DealCard extends StatefulWidget {
  const DealCard({required this.deal, required this.isSaved, required this.onSave, required this.onShop, super.key});

  final Deal deal;
  final bool isSaved;
  final VoidCallback onSave;
  final VoidCallback onShop;

  @override
  State<DealCard> createState() => _DealCardState();
}

class _DealCardState extends State<DealCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) => Card(
        color: Colors.white,
        elevation: 1,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(21)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      height: 54,
                      width: 54,
                      decoration: BoxDecoration(color: widget.deal.color, borderRadius: BorderRadius.circular(16)),
                      alignment: Alignment.center,
                      child: Text(widget.deal.initial, style: const TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w900)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(widget.deal.shop, style: const TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 16)),
                          const SizedBox(height: 3),
                          Text(widget.deal.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                          const SizedBox(height: 5),
                          Text(widget.deal.cashback, style: const TextStyle(color: leaf, fontWeight: FontWeight.w800, fontSize: 12)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: widget.isSaved ? 'Remove saved deal' : 'Save deal',
                      onPressed: widget.onSave,
                      icon: Icon(widget.isSaved ? Icons.favorite : Icons.favorite_border, color: widget.isSaved ? const Color(0xFFE15B65) : leaf),
                    ),
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeInOut,
                  child: _expanded
                      ? Padding(
                          padding: const EdgeInsets.only(top: 11),
                          child: Row(
                            children: <Widget>[
                              const Expanded(child: Text('Check merchant terms before buying.', style: TextStyle(color: Colors.black54, fontSize: 11))),
                              FilledButton.tonal(onPressed: widget.onShop, child: const Text('Shop deal')),
                            ],
                          ),
                        )
                      : const SizedBox(width: double.infinity, height: 0),
                ),
              ],
            ),
          ),
        ),
      );
}

class SavedScreen extends StatelessWidget {
  const SavedScreen({required this.deals, required this.savedShops, required this.onSave, required this.onShop, super.key});

  final List<Deal> deals;
  final Set<String> savedShops;
  final ValueChanged<String> onSave;
  final VoidCallback onShop;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 23, 20, 30),
        children: <Widget>[
          const Text('Your saved deals', style: TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 25)),
          const SizedBox(height: 4),
          const Text('Keep your favourites close.', style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 18),
          if (deals.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(23)),
              child: const Column(
                children: <Widget>[
                  Icon(Icons.favorite_border, color: leaf, size: 38),
                  SizedBox(height: 10),
                  Text('Your shortlist starts here', style: TextStyle(fontWeight: FontWeight.w800, color: ink)),
                  SizedBox(height: 4),
                  Text('Tap the heart on a deal to save it.', style: TextStyle(color: Colors.black54)),
                ],
              ),
            )
          else
            ...deals.map((Deal deal) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DealCard(deal: deal, isSaved: savedShops.contains(deal.shop), onSave: () => onSave(deal.shop), onShop: onShop),
                )),
        ],
      );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(22),
        children: <Widget>[
          const Text('Your account', style: TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 25)),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(21),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(23)),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Welcome to Shop and Earn', style: TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 17)),
                SizedBox(height: 8),
                Text('Confirmed cashback and account settings will appear here after tracking and sign-in are connected.', style: TextStyle(color: Colors.black54, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: mint, borderRadius: BorderRadius.circular(20)),
            child: const Text('Prototype preview · No real purchases or payouts are connected yet.', style: TextStyle(color: leaf, fontWeight: FontWeight.w700)),
          ),
        ],
      );
}
