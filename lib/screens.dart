// © عبود - جميع الحقوق محفوظة
import 'dart:io';

import 'package:flutter/material.dart';

import 'api.dart';
import 'wallpaper_service.dart';

// ======================= الصفحة الرئيسية =======================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Wallpaper> _items = [];
  int _nextPage = 1;
  bool _hasMore = true;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    if (_loading) return;
    final page = refresh ? 1 : _nextPage;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await WallpaperApi.fetchPage(page);
      if (!mounted) return;
      setState(() {
        if (refresh) _items.clear();
        _items.addAll(list);
        _nextPage = page + 1;
        _hasMore = list.length == pageSize;
      });
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _footer() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return _ErrorBox(
        message: _error!,
        onRetry: () => _load(refresh: _items.isEmpty),
      );
    }
    if (_items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: Text('لا توجد خلفيات حاليًا')),
      );
    }
    if (_hasMore) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Center(
          child: FilledButton.tonalIcon(
            onPressed: () => _load(),
            icon: const Icon(Icons.expand_more),
            label: const Text('تحميل المزيد'),
          ),
        ),
      );
    }
    return const SizedBox(height: 24);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ثيمات ريلمي 🎨'),
      ),
      body: RefreshIndicator(
        onRefresh: () => _load(refresh: true),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(12),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.58,
                ),
                itemCount: _items.length,
                itemBuilder: (context, i) {
                  final wallpaper = _items[i];
                  return _WallpaperTile(
                    wallpaper: wallpaper,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PreviewPage(wallpaper: wallpaper),
                      ),
                    ),
                  );
                },
              ),
            ),
            SliverToBoxAdapter(child: _footer()),
          ],
        ),
      ),
    );
  }
}

class _WallpaperTile extends StatelessWidget {
  final Wallpaper wallpaper;
  final VoidCallback onTap;

  const _WallpaperTile({required this.wallpaper, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              wallpaper.thumbUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : ColoredBox(
                      color: scheme.surfaceContainerHighest,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
              errorBuilder: (context, error, stack) => ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: const Icon(Icons.broken_image_outlined),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black87, Colors.transparent],
                  ),
                ),
                child: Text(
                  wallpaper.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBox({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.wifi_off_rounded,
            size: 40,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
        ],
      ),
    );
  }
}

// ======================= صفحة المعاينة =======================

class PreviewPage extends StatefulWidget {
  final Wallpaper wallpaper;

  const PreviewPage({super.key, required this.wallpaper});

  @override
  State<PreviewPage> createState() => _PreviewPageState();
}

class _PreviewPageState extends State<PreviewPage> {
  File? _file;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  Future<void> _prepare() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final f = await WallpaperApi.downloadFull(widget.wallpaper);
      if (mounted) setState(() => _file = f);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _run(Future<void> Function() action, String successMessage) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final file = _file;
    if (file == null) return;
    await _run(
      () => WallpaperService.saveToGallery(file.path),
      'تم الحفظ في معرض الصور ✅',
    );
  }

  Future<void> _chooseTarget() async {
    final file = _file;
    if (file == null) return;

    final target = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'تعيين الخلفية على',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('الشاشة الرئيسية'),
              onTap: () => Navigator.pop(ctx, 1),
            ),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: const Text('شاشة القفل'),
              onTap: () => Navigator.pop(ctx, 2),
            ),
            ListTile(
              leading: const Icon(Icons.phone_android),
              title: const Text('الشاشتين معًا'),
              onTap: () => Navigator.pop(ctx, 3),
            ),
          ],
        ),
      ),
    );

    if (target == null || !mounted) return;
    await _run(
      () => WallpaperService.setWallpaper(file.path, target),
      'تم تعيين الخلفية ✅',
    );
  }

  Widget _body() {
    final file = _file;
    if (file != null) {
      return InteractiveViewer(
        minScale: 1,
        maxScale: 4,
        child: Center(child: Image.file(file, fit: BoxFit.contain)),
      );
    }
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error ?? 'تعذّر تحميل الصورة',
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _prepare,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ready = _file != null && !_busy;
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black38,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.wallpaper.author,
          style: const TextStyle(fontSize: 14),
        ),
      ),
      body: _body(),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                  ),
                  onPressed: ready ? _save : null,
                  icon: const Icon(Icons.save_alt),
                  label: const Text('حفظ'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: ready ? _chooseTarget : null,
                  icon: const Icon(Icons.wallpaper),
                  label: const Text('تعيين كخلفية'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
