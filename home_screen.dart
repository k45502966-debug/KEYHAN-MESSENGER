import 'package:app_links/app_links.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/keyhan_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/call_model.dart';
import '../../providers/app_providers.dart';
import '../../widgets/keyhan_logo.dart';
import '../../widgets/story_ring_bar.dart';
import '../call/call_history_screen.dart';
import '../call/incoming_call_screen.dart';
import '../chat/chat_screen.dart';
import '../chat/create_group_screen.dart';
import '../contacts/contacts_screen.dart';
import '../settings/settings_screen.dart';
import '../stories/create_story_screen.dart';
import '../stories/story_viewer_screen.dart';
import 'search_users_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with WidgetsBindingObserver {
  int _tabIndex = 0;
  String? _shownCallId;
  late final AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initDeepLinks();
  }

  void _initDeepLinks() {
    _appLinks = AppLinks();
    _appLinks.uriLinkStream.listen((uri) async {
      if (uri.pathSegments.length >= 2 && uri.pathSegments[0] == 'join') {
        final code = uri.pathSegments[1];
        try {
          final chatId = await ref.read(chatServiceProvider).joinGroupByInviteCode(code);
          if (mounted && chatId.isNotEmpty) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ChatScreen(
                  chatId: chatId,
                  title: 'گروه کیهان',
                  isGroup: true,
                ),
              ),
            );
          }
        } catch (_) {}
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final authService = ref.read(authServiceProvider);
    if (state == AppLifecycleState.resumed) {
      authService.setPresence(true);
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      authService.setPresence(false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    ref.listen<AsyncValue<CallModel?>>(incomingCallProvider, (_, next) {
      final call = next.valueOrNull;
      if (call != null && call.callId != _shownCallId && mounted) {
        _shownCallId = call.callId;
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => IncomingCallScreen(call: call)),
        );
      }
    });

    final pages = [
      _buildChatsTab(context, l10n),
      const CallHistoryScreen(),
      const ContactsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: pages[_tabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: const Icon(Icons.chat_bubble_rounded),
            label: l10n.tr('chats'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.call_outlined),
            selectedIcon: const Icon(Icons.call_rounded),
            label: l10n.tr('calls'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.contacts_outlined),
            selectedIcon: const Icon(Icons.contacts_rounded),
            label: l10n.tr('contacts'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: l10n.tr('settings'),
          ),
        ],
      ),
    );
  }

  Widget _buildChatsTab(BuildContext context, AppLocalizations l10n) {
    final chatsAsync = ref.watch(myChatsProvider);
    final storiesAsync = ref.watch(activeStoriesProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const KeyhanLogo(size: 32, showGlow: false),
            const SizedBox(width: 10),
            Text(l10n.tr('app_name')),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SearchUsersScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.group_add_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CreateGroupScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          storiesAsync.when(
            data: (stories) => StoryRingBar(
              stories: stories,
              onAddStory: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CreateStoryScreen()),
                );
              },
              onOpenStory: (authorStories) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => StoryViewerScreen(stories: authorStories),
                  ),
                );
              },
            ),
            loading: () => const SizedBox(height: 96),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const Divider(height: 1),
          Expanded(
            child: chatsAsync.when(
              data: (chats) {
                if (chats.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        l10n.tr('no_chats'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: chats.length,
                  separatorBuilder: (_, __) => const Divider(height: 1, indent: 76),
                  itemBuilder: (context, index) {
                    final chat = chats[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      leading: CircleAvatar(
                        radius: 26,
                        backgroundColor: KeyhanColors.cosmicBlue,
                        backgroundImage: chat.photoUrl.isNotEmpty
                            ? CachedNetworkImageProvider(chat.photoUrl)
                            : null,
                        child: chat.photoUrl.isEmpty
                            ? Icon(
                                chat.isGroup ? Icons.groups_rounded : Icons.person_rounded,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              chat.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            DateFormatter.formatMessageTime(chat.updatedAt),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      subtitle: Row(
                        children: [
                          Expanded(
                            child: Text(
                              chat.lastMessagePreview,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (chat.unreadCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                gradient: KeyhanColors.brandGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${chat.unreadCount}',
                                style: const TextStyle(color: Colors.white, fontSize: 11),
                              ),
                            ),
                        ],
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              chatId: chat.chatId,
                              title: chat.title,
                              photoUrl: chat.photoUrl,
                              peerUid: chat.peerUid,
                              isGroup: chat.isGroup,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
            ),
          ),
        ],
      ),
    );
  }
}
