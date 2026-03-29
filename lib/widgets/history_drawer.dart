import 'package:ai_et_concierge/core/app_theme.dart';
import 'package:ai_et_concierge/models/session_item.dart';
import 'package:ai_et_concierge/services/api_service.dart';
import 'package:flutter/material.dart';

class HistoryDrawer extends StatefulWidget {
  final void Function(String sessionId, String title)? onSessionSelected;

  const HistoryDrawer({super.key, this.onSessionSelected});

  @override
  State<HistoryDrawer> createState() => _HistoryDrawerState();
}

class _HistoryDrawerState extends State<HistoryDrawer> {
  bool loading = true;
  List<SessionItem> sessions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final result = await ApiService.getSessions();
      setState(() {
        sessions = result;
        loading = false;
      });
    } catch (_) {
      setState(() {
        sessions = [];
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.bg,
      child: SafeArea(
        child: Column(
          children: [
            const ListTile(
              title: Text(
                'Chat History',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
              subtitle: Text('Your previous ET AI conversations'),
            ),
            const Divider(height: 1),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : sessions.isEmpty
                      ? const Center(child: Text('No history yet'))
                      : ListView.separated(
                          itemCount: sessions.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, i) {
                            final s = sessions[i];
                            return ListTile(
                              title: Text(s.title),
                              subtitle: Text(
                                s.updatedAt.toLocal().toString(),
                                style: const TextStyle(fontSize: 12),
                              ),
                              onTap: () {
                                Navigator.pop(context);
                                widget.onSessionSelected?.call(s.id, s.title);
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