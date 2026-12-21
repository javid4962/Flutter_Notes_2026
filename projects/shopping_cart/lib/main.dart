import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart' as pv;
import 'package:flutter_riverpod/flutter_riverpod.dart' as rv;
import 'package:flutter_bloc/flutter_bloc.dart' as fb;

import 'cart.dart';

void main() => runApp(const MaterialApp(home: Lab()));

enum Method {
  setState,
  valueNotifier,
  changeNotifier,
  provider,
  riverpod,
  cubit,
  bloc,
}

class Lab extends StatelessWidget {
  const Lab({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Stationery cart lab')),
    body: ListView(
      children: [
        const ListTile(
          title: Text(
            'Choose a state approach. Each visit starts an empty cart.',
          ),
        ),
        for (final m in Method.values)
          ListTile(
            title: Text(m.name),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: Text(m.name)),
                  body: example(m),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

typedef Send = void Function(CartAction);

Widget view(Cart cart, Send send) => ListView(
  padding: const EdgeInsets.all(16),
  children: [
    for (final product in Product.values)
      Column(
        children: [
          Text('${product.name} · ${rupees(product.paise)}'),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Remove ${product.name}',
                onPressed: cart.quantities.containsKey(product)
                    ? () => send(CartAction.remove(product))
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Text('${cart.quantities[product] ?? 0}'),
              IconButton(
                tooltip: 'Add ${product.name}',
                onPressed: () => send(CartAction.add(product)),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ],
      ),
    Text('Total ${rupees(cart.total)}', textAlign: TextAlign.center),
    FilledButton(
      onPressed: cart.quantities.isEmpty
          ? null
          : () => send(const CartAction.clear()),
      child: const Text('Clear'),
    ),
  ],
);

Widget example(Method method) => switch (method) {
  Method.setState ||
  Method.valueNotifier ||
  Method.changeNotifier => LocalCart(method),
  Method.provider => pv.ChangeNotifierProvider(
    create: (_) => CartModel(),
    child: pv.Consumer<CartModel>(
      builder: (_, model, _) => view(model.cart, model.send),
    ),
  ),
  Method.riverpod => rv.ProviderScope(
    child: rv.Consumer(
      builder: (_, ref, _) =>
          view(ref.watch(cartProvider), ref.read(cartProvider.notifier).send),
    ),
  ),
  Method.cubit => fb.BlocProvider(
    create: (_) => CartCubit(),
    child: fb.BlocBuilder<CartCubit, Cart>(
      builder: (context, cart) =>
          view(cart, fb.BlocProvider.of<CartCubit>(context).send),
    ),
  ),
  Method.bloc => fb.BlocProvider(
    create: (_) => CartBloc(),
    child: fb.BlocBuilder<CartBloc, Cart>(
      builder: (context, cart) =>
          view(cart, fb.BlocProvider.of<CartBloc>(context).add),
    ),
  ),
};

class LocalCart extends StatefulWidget {
  const LocalCart(this.method, {super.key});
  final Method method;
  @override
  State<LocalCart> createState() => _LocalCartState();
}

class _LocalCartState extends State<LocalCart> {
  Cart cart = const Cart.empty();
  ValueNotifier<Cart>? value;
  CartModel? model;
  @override
  void dispose() {
    value?.dispose();
    model?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.method == Method.setState) {
      return view(cart, (action) => setState(() => cart = cart.apply(action)));
    }
    if (widget.method == Method.valueNotifier) {
      final state = value ??= ValueNotifier(const Cart.empty());
      return ValueListenableBuilder(
        valueListenable: state,
        builder: (_, current, _) =>
            view(current, (action) => state.value = state.value.apply(action)),
      );
    }
    final state = model ??= CartModel();
    return ListenableBuilder(
      listenable: state,
      builder: (_, _) => view(state.cart, state.send),
    );
  }
}

class CartModel extends ChangeNotifier {
  Cart cart = const Cart.empty();
  void send(CartAction action) {
    cart = cart.apply(action);
    notifyListeners();
  }
}

final cartProvider = rv.NotifierProvider<CartNotifier, Cart>(CartNotifier.new);

class CartNotifier extends rv.Notifier<Cart> {
  @override
  Cart build() => const Cart.empty();
  void send(CartAction action) => state = state.apply(action);
}

class CartCubit extends fb.Cubit<Cart> {
  CartCubit() : super(const Cart.empty());
  void send(CartAction action) => emit(state.apply(action));
}

class CartBloc extends fb.Bloc<CartAction, Cart> {
  CartBloc() : super(const Cart.empty()) {
    on<CartAction>((action, emit) => emit(state.apply(action)));
  }
}
