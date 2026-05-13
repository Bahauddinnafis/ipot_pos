import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import '../../features/customer_ordering/data/repositories/mock_customer_ordering_repository.dart';
import '../../features/customer_ordering/domain/repositories/customer_ordering_repository.dart';
import '../../features/customer_ordering/presentation/cubits/cart_cubit.dart';
import '../../features/customer_ordering/presentation/cubits/menu_cubit.dart';
import '../../features/customer_ordering/presentation/cubits/order_cubit.dart';
import '../../features/customer_ordering/presentation/pages/scanner_page.dart';
import '../theme/app_theme.dart';

class IpotApp extends StatelessWidget {
  const IpotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Provider<CustomerOrderingRepository>(
      create: (_) => MockCustomerOrderingRepository(),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => CartCubit()),
          BlocProvider(
            create: (context) =>
                MenuCubit(context.read<CustomerOrderingRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                OrderCubit(context.read<CustomerOrderingRepository>()),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'IPOT POS',
          theme: buildAppTheme(),
          home: const ScannerPage(),
        ),
      ),
    );
  }
}