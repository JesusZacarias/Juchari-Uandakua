import 'package:flutter/material.dart';

class CustomNavigatorItem extends StatelessWidget {
  final IconData icon;
  const CustomNavigatorItem({super.key, this.icon = Icons.home_outlined});
  @override
  Widget build(BuildContext context) => Icon(icon);
}
