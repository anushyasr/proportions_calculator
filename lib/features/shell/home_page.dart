import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/layout/window_size.dart';
import '../../core/tools/favourites_controller.dart';
import '../../core/tools/tool_registry.dart';
import '../../l10n/app_localizations.dart';
import 'list_detail.dart';
import 'tool_browser.dart';

/// `/`: the tool list. On an expanded screen it forwards to the first
/// favourite (or the first tool) in the list-detail layout.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _forwarding = false;

  String _defaultToolId(FavouritesController favourites) {
    for (final id in favourites.ids) {
      if (toolById(id) != null) return id;
    }
    return toolRegistry.first.id;
  }

  void _forwardOnce(String id) {
    if (_forwarding) return;
    _forwarding = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _forwarding = false;
      if (!mounted) return;
      final current = ModalRoute.of(context)?.isCurrent ?? false;
      if (current && WindowSize.of(context) == WindowSize.expanded) {
        context.go('/tool/$id');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (WindowSize.of(context) == WindowSize.expanded) {
      final id = _defaultToolId(context.favourites);
      _forwardOnce(id);
      return ListDetail(selectedId: id, detail: const SizedBox.expand());
    }
    return Scaffold(
      body: ToolBrowser(
        style: ToolListStyle.cards,
        onOpen: (id) => context.go('/tool/$id'),
        headerSlivers: [
          SliverAppBar.large(
            title: Text(l10n.homeTitle),
            actions: [
              IconButton(
                tooltip: l10n.settingsTitle,
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
