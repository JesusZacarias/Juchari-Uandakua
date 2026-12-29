import 'package:flutter/material.dart';
import '../../features/home/presentation/widgets/custom_navigator_bar.dart';

/// Conserva fija la navegación inferior mientras cambian las pantallas.
class AppShell extends StatelessWidget {
  final Widget child;
  final String location;
  const AppShell({super.key, required this.child, required this.location});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: child,
    bottomNavigationBar: CustomNavigatorBar(location: location),
  );
}
