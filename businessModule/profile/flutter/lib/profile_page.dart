import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'profile_api.dart';

const List<String> _tabKeys = <String>['article', 'collect', 'history'];
const List<String> _tabLabels = <String>['文章', '收藏', '浏览历史'];

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.api = const ProfileApi()});

  final ProfileApi api;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  ProfileSummary? _summary;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final ProfileSummary summary = await widget.api.fetchProfile();
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _error = null;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileSummary? summary = _summary;
    return DefaultTabController(
      length: _tabKeys.length,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: <Widget>[
              if (summary == null)
                SizedBox(
                  height: 180,
                  child: _StatusView(
                    message: _error == null ? '加载中' : '资料加载失败',
                    onRetry: _error == null ? null : _loadProfile,
                  ),
                )
              else
                _ProfileHeader(summary: summary),
              TabBar(
                tabs: <Widget>[for (final String label in _tabLabels) Tab(text: label)],
              ),
              Expanded(
                child: TabBarView(
                  children: <Widget>[
                    for (final String tab in _tabKeys)
                      _ContentList(tab: tab, api: widget.api),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.summary});

  final ProfileSummary summary;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _Avatar(summary: summary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      summary.nickname,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'UID ${summary.uid}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    if (summary.bio.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(summary.bio, style: theme.textTheme.bodyMedium),
                    ],
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.edit_outlined),
                tooltip: '编辑资料',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              _Stat(value: summary.following, label: '关注'),
              _Stat(value: summary.followers, label: '粉丝'),
              _Stat(value: summary.likes, label: '获赞'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.summary});

  final ProfileSummary summary;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String initial =
        summary.nickname.isEmpty ? '?' : summary.nickname.substring(0, 1);
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(shape: BoxShape.circle, color: colors.primaryContainer),
      clipBehavior: Clip.antiAlias,
      child: summary.avatarUrl.isEmpty
          ? Center(
              child: Text(
                initial,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: colors.onPrimaryContainer,
                ),
              ),
            )
          : Image.network(summary.avatarUrl, fit: BoxFit.cover),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            _compact(value),
            style:
                theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }

  static String _compact(int value) {
    if (value < 10000) return '$value';
    return '${(value / 10000).toStringAsFixed(1)}w';
  }
}

class _ContentList extends StatefulWidget {
  const _ContentList({required this.tab, required this.api});

  final String tab;
  final ProfileApi api;

  @override
  State<_ContentList> createState() => _ContentListState();
}

class _ContentListState extends State<_ContentList>
    with AutomaticKeepAliveClientMixin {
  final List<ProfileContent> _items = <ProfileContent>[];
  final ScrollController _scrollController = ScrollController();
  bool _loading = false;
  bool _hasMore = true;
  Object? _error;
  int _page = 0;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _load(refresh: true);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final ScrollPosition position = _scrollController.position;
    if (position.pixels > position.maxScrollExtent - 160) {
      _load();
    }
  }

  Future<void> _load({bool refresh = false}) async {
    if (_loading || (!refresh && !_hasMore)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final int page = refresh ? 0 : _page;
      final List<ProfileContent> pageItems =
          await widget.api.fetchContents(widget.tab, page);
      if (!mounted) return;
      setState(() {
        if (refresh) _items.clear();
        _items.addAll(pageItems);
        _page = page + 1;
        _hasMore = pageItems.isNotEmpty;
        _loading = false;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final ThemeData theme = Theme.of(context);
    if (_items.isEmpty) {
      return _StatusView(
        message: _loading
            ? '加载中'
            : _error != null
                ? '内容加载失败'
                : '还没有内容',
        onRetry: _loading || _error == null ? null : () => _load(refresh: true),
      );
    }
    return RefreshIndicator(
      onRefresh: () => _load(refresh: true),
      child: GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.78,
        ),
        itemCount: _items.length + (_loading ? 1 : 0),
        itemBuilder: (BuildContext context, int index) {
          if (index >= _items.length) {
            return const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          }
          final ProfileContent content = _items[index];
          return Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Container(
                    width: double.infinity,
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: content.coverUrl.isEmpty
                        ? null
                        : Image.network(content.coverUrl, fit: BoxFit.cover),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                  child: Text(
                    content.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                  child: Text(
                    '${content.readCount} 次阅读',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatusView extends StatelessWidget {
  const _StatusView({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('重试')),
        ],
      ),
    );
  }
}
