import 'package:ai_et_concierge/core/app_theme.dart';
import 'package:flutter/material.dart';

class ServicesDrawer extends StatelessWidget {
  final void Function(String service)? onSelected;

  const ServicesDrawer({super.key, this.onSelected});

  @override
  Widget build(BuildContext context) {
    final services = [
      ('News', Icons.newspaper),
      ('Markets', Icons.show_chart),
      ('ET Prime', Icons.workspace_premium),
      ('Masterclasses', Icons.school),
      ('Corporate Events', Icons.event),
      ('Wealth Summit', Icons.apartment),
    ];

    return Drawer(
      backgroundColor: AppTheme.bg,
      child: SafeArea(
        child: Column(
          children: [
            const ListTile(
              title: Text(
                'ET Services',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
              subtitle: Text('Explore ET ecosystem services'),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                itemCount: services.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final item = services[i];
                  return ListTile(
                    leading: Icon(item.$2, color: AppTheme.etRed),
                    title: Text(item.$1),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: () {
                      Navigator.pop(context);
                      onSelected?.call(item.$1);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}