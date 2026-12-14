import 'package:flutter/material.dart';
import '../../../../core/const/app_colors.dart';

class Header extends StatelessWidget {
  const Header({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 32, bottom: 28),
    child: Column(
      children: [
        ExcludeSemantics(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .72),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              size: 52,
              color: AppColors.primaryPurple,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Juchári Uandákua',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 8),
        Text(
          "Aprende P’urhépecha",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: const Color(0xFF56736D),
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    ),
  );
}
