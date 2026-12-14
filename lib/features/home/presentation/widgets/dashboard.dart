import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/const/app_colors.dart';
import 'dashboard_item.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final single = MediaQuery.textScalerOf(context).scale(1) > 1.4;
      final items = [
        DashboardItem(
          title: 'Diccionario',
          subtitle: 'Explora nuestra palabra',
          color: AppColors.purpleSoft,
          iconColor: AppColors.primaryPurple,
          icon: Icons.auto_stories_rounded,
          onTap: () => context.go('/dictionary'),
        ),
        DashboardItem(
          title: 'Favoritos',
          subtitle: 'Vuelve a tus palabras',
          color: AppColors.greenSoft,
          iconColor: const Color(0xFF4C654D),
          icon: Icons.star_rounded,
          onTap: () => context.go('/favorites'),
        ),
        const DashboardItem(
          title: 'Aprender',
          subtitle: 'Próximamente',
          color: AppColors.blueSoft,
          iconColor: Color(0xFF426A78),
          icon: Icons.school_rounded,
        ),
        const DashboardItem(
          title: 'Progreso',
          subtitle: 'Próximamente',
          color: AppColors.yellowSoft,
          iconColor: Color(0xFF80601E),
          icon: Icons.insights_rounded,
        ),
      ];
      if (single) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in items)
              Padding(padding: const EdgeInsets.only(bottom: 16), child: item),
          ],
        );
      }
      return Column(
        children: [
          for (var index = 0; index < items.length; index += 2)
            Padding(
              padding: EdgeInsets.only(bottom: index == 0 ? 16 : 0),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: items[index]),
                    const SizedBox(width: 16),
                    Expanded(child: items[index + 1]),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}
