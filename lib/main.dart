import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tienda',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2B2D42),
          primary: const Color(0xFF2B2D42),
          secondary: const Color(0xFFEF233C),
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

// ─── MODELOS ───────────────────────────────────────────────────────────────────

class Product {
  final int id;
  final String name;
  final String brand;
  final String description;
  final double price;
  final double rating;
  final int reviews;
  final String imagePath; // ej: 'assets/images/sony_wh1000xm5.png'
  final String tag;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.description,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.imagePath,
    required this.tag,
  });
}

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}

// ─── PRODUCTOS ─────────────────────────────────────────────────────────────────
// Cambiá los imagePath por las rutas reales de tus assets.
// No olvides declararlos en pubspec.yaml:
//   flutter:
//     assets:
//       - assets/images/

final List<Product> products = [
  const Product(
    id: 1,
    name: 'WH-1000XM5',
    brand: 'Sony',
    description:
        'Los mejores auriculares con cancelación de ruido que probé. La batería dura lo que dicen y el sonido es muy limpio. El estuche es más grande de lo que esperaba.',
    price: 127.49,
    rating: 4.7,
    reviews: 2341,
    imagePath: 'assets/images/producto1.png',
    tag: 'Más vendido',
  ),
  const Product(
    id: 2,
    name: 'Apple Watch SE (2da gen)',
    brand: 'Apple',
    description:
        'Buen reloj si ya usás iPhone. El GPS funciona bien para correr. No tiene ECG como el Series 9 pero para uso diario cumple de sobra.',
    price: 219.00,
    rating: 4.3,
    reviews: 876,
    imagePath: 'assets/images/producto2.png',
    tag: 'Nuevo',
  ),
  const Product(
    id: 3,
    name: 'MX Keys Mini',
    brand: 'Logitech',
    description:
        'Teclado compacto inalámbrico con retroiluminación inteligente. Lo uso conectado a 3 dispositivos al mismo tiempo. Muy buen tacto para ser de membrana.',
    price: 89.95,
    rating: 4.5,
    reviews: 1102,
    imagePath: 'assets/images/producto3.png',
    tag: '',
  ),
  const Product(
    id: 4,
    name: 'Instax Mini 12',
    brand: 'Fujifilm',
    description:
        'Cámara instantánea sencilla de usar. Las fotos salen bien iluminadas en interiores. Las películas son el gasto recurrente a considerar.',
    price: 74.99,
    rating: 4.6,
    reviews: 3890,
    imagePath: 'assets/images/producto4.png',
    tag: '',
  ),
  const Product(
    id: 5,
    name: 'Rolltop 25L',
    brand: 'Nomatic',
    description:
        'Mochila de viaje con cierre enrollable. Cabe laptop de 16" sin problema. Costosa pero muy bien construida, ya lleva 2 años de uso diario.',
    price: 142.50,
    rating: 3.9,
    reviews: 412,
    imagePath: 'assets/images/producto5.png',
    tag: '',
  ),
  const Product(
    id: 6,
    name: 'ScreenBar Halo',
    brand: 'BenQ',
    description:
        'Lámpara para monitor con luz trasera que reduce el cansancio visual. Se controla con un dial inalámbrico. Notás la diferencia en sesiones largas.',
    price: 169.00,
    rating: 4.8,
    reviews: 654,
    imagePath: 'assets/images/producto6.png',
    tag: 'Top rated',
  ),
];

// ─── WIDGET DE IMAGEN DE PRODUCTO ─────────────────────────────────────────────
// Widget reutilizable que carga la imagen y muestra un placeholder si falla.

class ProductImage extends StatelessWidget {
  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      imagePath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        // Placeholder mientras no tenés las imágenes
        return Container(
          width: width,
          height: height,
          color: const Color(0xFFF2F2F2),
          child: const Center(
            child: Icon(
              Icons.image_outlined,
              size: 40,
              color: Color(0xFFCCCCCC),
            ),
          ),
        );
      },
    );
  }
}

// ─── ESTADO CARRITO ────────────────────────────────────────────────────────────

class CartState extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;
  int get totalItems => _items.fold(0, (s, i) => s + i.quantity);
  double get totalPrice =>
      _items.fold(0.0, (s, i) => s + i.product.price * i.quantity);

  void addProduct(Product p) {
    final idx = _items.indexWhere((i) => i.product.id == p.id);
    if (idx >= 0) {
      _items[idx].quantity++;
    } else {
      _items.add(CartItem(product: p));
    }
    notifyListeners();
  }

  void remove(int id) {
    _items.removeWhere((i) => i.product.id == id);
    notifyListeners();
  }

  void increase(int id) {
    final idx = _items.indexWhere((i) => i.product.id == id);
    if (idx >= 0) {
      _items[idx].quantity++;
      notifyListeners();
    }
  }

  void decrease(int id) {
    final idx = _items.indexWhere((i) => i.product.id == id);
    if (idx >= 0) {
      if (_items[idx].quantity > 1) {
        _items[idx].quantity--;
      } else {
        _items.removeAt(idx);
      }
      notifyListeners();
    }
  }

  bool inCart(int id) => _items.any((i) => i.product.id == id);
}

// ─── PANTALLA PRINCIPAL ────────────────────────────────────────────────────────

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _tab = 0;
  Product? _selected;
  final CartState _cart = CartState();

  void _selectProduct(Product p) {
    setState(() {
      _selected = p;
      _tab = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(cart: _cart, onTap: _selectProduct),
      DetailScreen(
          product: _selected,
          cart: _cart,
          goHome: () => setState(() => _tab = 0)),
      CartScreen(cart: _cart),
    ];

    return ListenableBuilder(
      listenable: _cart,
      builder: (context, _) => Scaffold(
        body: screens[_tab],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _tab,
          onTap: (i) => setState(() => _tab = i),
          selectedItemColor: const Color(0xFFEF233C),
          unselectedItemColor: Colors.black45,
          backgroundColor: Colors.white,
          elevation: 12,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.storefront_outlined),
              activeIcon: Icon(Icons.storefront),
              label: 'Inicio',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.wysiwyg_outlined),
              activeIcon: Icon(Icons.wysiwyg),
              label: 'Producto',
            ),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: _cart.totalItems > 0,
                label: Text('${_cart.totalItems}'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
              activeIcon: Badge(
                isLabelVisible: _cart.totalItems > 0,
                label: Text('${_cart.totalItems}'),
                child: const Icon(Icons.shopping_bag),
              ),
              label: 'Carrito',
            ),
          ],
        ),
      ),
    );
  }
}

// ─── HOME ──────────────────────────────────────────────────────────────────────

class HomeScreen extends StatelessWidget {
  final CartState cart;
  final void Function(Product) onTap;

  const HomeScreen({super.key, required this.cart, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Buenos días'
        : hour < 18
            ? 'Buenas tardes'
            : 'Buenas noches';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Mercado',
          style: TextStyle(
            color: Color(0xFF2B2D42),
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: -0.5,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.search, color: Color(0xFF2B2D42)),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                '$greeting 👋',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2B2D42),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 2, 16, 16),
              child: Text(
                '¿Qué estás buscando hoy?',
                style: TextStyle(fontSize: 14, color: Colors.black45),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _ProductCard(
                  product: products[i],
                  cart: cart,
                  onTap: () => onTap(products[i]),
                ),
                childCount: products.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.68,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final CartState cart;
  final VoidCallback onTap;

  const _ProductCard({
    required this.product,
    required this.cart,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        final added = cart.inCart(product.id);
        return GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Imagen ──
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12)),
                      child: ProductImage(
                        imagePath: product.imagePath,
                        width: double.infinity,
                        height: 130,
                        fit: BoxFit.cover,
                      ),
                    ),
                    if (product.tag.isNotEmpty)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF233C),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            product.tag,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                // ── Info ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.brand,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.black38,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2B2D42),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 13, color: Color(0xFFFFB703)),
                          const SizedBox(width: 3),
                          Text(
                            product.rating.toString(),
                            style: const TextStyle(
                                fontSize: 11, color: Colors.black54),
                          ),
                          Text(
                            ' (${product.reviews})',
                            style: const TextStyle(
                                fontSize: 10, color: Colors.black38),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2B2D42),
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => cart.addProduct(product),
                        child: Container(
                          width: double.infinity,
                          height: 30,
                          decoration: BoxDecoration(
                            color: added
                                ? const Color(0xFFF2F2F2)
                                : const Color(0xFF2B2D42),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: Text(
                              added ? '✓ En carrito' : 'Agregar',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: added ? Colors.black45 : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── DETALLE ───────────────────────────────────────────────────────────────────

class DetailScreen extends StatelessWidget {
  final Product? product;
  final CartState cart;
  final VoidCallback goHome;

  const DetailScreen({
    super.key,
    required this.product,
    required this.cart,
    required this.goHome,
  });

  @override
  Widget build(BuildContext context) {
    if (product == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7F7F7),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Detalle',
            style: TextStyle(
                color: Color(0xFF2B2D42), fontWeight: FontWeight.w700),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.touch_app_outlined,
                  size: 56, color: Colors.black26),
              const SizedBox(height: 14),
              const Text(
                'Toca un producto para verlo',
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: goHome,
                child: const Text(
                  'Ir al inicio',
                  style: TextStyle(color: Color(0xFFEF233C)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        final added = cart.inCart(product!.id);
        return Scaffold(
          backgroundColor: const Color(0xFFF7F7F7),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xFF2B2D42)),
              onPressed: goHome,
            ),
            title: Text(
              product!.brand,
              style: const TextStyle(
                  color: Color(0xFF2B2D42), fontWeight: FontWeight.w700),
            ),
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Imagen grande ──
                ProductImage(
                  imagePath: product!.imagePath,
                  width: double.infinity,
                  height: 280,
                  fit: BoxFit.cover,
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            product!.brand.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black38,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                          if (product!.tag.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF233C),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                product!.tag,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        product!.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2B2D42),
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ...List.generate(
                            5,
                            (i) => Icon(
                              Icons.star_rounded,
                              size: 16,
                              color: i < product!.rating.floor()
                                  ? const Color(0xFFFFB703)
                                  : Colors.black12,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${product!.rating} · ${product!.reviews} opiniones',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.black45),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '\$${product!.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2B2D42),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Envío gratis a todo el país',
                        style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF2DC653),
                            fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Descripción',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2B2D42),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product!.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                          height: 1.65,
                        ),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () => cart.addProduct(product!),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: added
                                ? const Color(0xFFEEEEEE)
                                : const Color(0xFFEF233C),
                            foregroundColor:
                                added ? Colors.black45 : Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            added
                                ? '✓  Ya lo tenés en el carrito'
                                : 'Agregar al carrito',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── CARRITO ───────────────────────────────────────────────────────────────────

class CartScreen extends StatelessWidget {
  final CartState cart;

  const CartScreen({super.key, required this.cart});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF7F7F7),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: Text(
              cart.items.isEmpty
                  ? 'Carrito'
                  : 'Carrito  (${cart.totalItems} ${cart.totalItems == 1 ? 'item' : 'items'})',
              style: const TextStyle(
                color: Color(0xFF2B2D42),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: cart.items.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_bag_outlined,
                          size: 60, color: Colors.black12),
                      SizedBox(height: 12),
                      Text(
                        'Todavía no hay nada acá',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        itemCount: cart.items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (_, i) =>
                            _CartRow(item: cart.items[i], cart: cart),
                      ),
                    ),
                    _CheckoutPanel(cart: cart),
                  ],
                ),
        );
      },
    );
  }
}

class _CartRow extends StatelessWidget {
  final CartItem item;
  final CartState cart;

  const _CartRow({required this.item, required this.cart});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          // ── Miniatura ──
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: ProductImage(
              imagePath: item.product.imagePath,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.product.brand,
                    style: const TextStyle(
                        fontSize: 10, color: Colors.black38)),
                Text(
                  item.product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: Color(0xFF2B2D42),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${(item.product.price * item.quantity).toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2B2D42),
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              GestureDetector(
                onTap: () => cart.remove(item.product.id),
                child: const Icon(Icons.close,
                    size: 16, color: Colors.black26),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _QtyButton(
                    icon: Icons.remove,
                    onTap: () => cart.decrease(item.product.id),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '${item.quantity}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                  ),
                  _QtyButton(
                    icon: Icons.add,
                    onTap: () => cart.increase(item.product.id),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 14, color: const Color(0xFF2B2D42)),
      ),
    );
  }
}

class _CheckoutPanel extends StatelessWidget {
  final CartState cart;

  const _CheckoutPanel({required this.cart});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 16,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal',
                  style: TextStyle(color: Colors.black45, fontSize: 14)),
              Text('\$${cart.totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 14)),
            ],
          ),
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Envío',
                  style: TextStyle(color: Colors.black45, fontSize: 14)),
              Text('Gratis',
                  style: TextStyle(
                      color: Color(0xFF2DC653),
                      fontWeight: FontWeight.w600)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2B2D42),
                ),
              ),
              Text(
                '\$${cart.totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2B2D42),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF233C),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Pagar',
                style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}