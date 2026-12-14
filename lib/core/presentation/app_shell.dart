import 'package:flutter/material.dart';
import '../../features/home/presentation/widgets/background.dart';
import '../../features/home/presentation/widgets/custom_navigator_bar.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  final String location;
  const AppShell({super.key, required this.child, required this.location});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      children: [
        const Positioned.fill(child: Background()),
        SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: child,
            ),
          ),
        ),
      ],
    ),
    bottomNavigationBar: CustomNavigatorBar(location: location),
  );
}
