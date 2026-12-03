import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/models/digital_content.dart';
import '../data/services/catalog_service.dart';
import '../utils/formatters.dart';
import '../widgets/page_theme.dart';
import 'content_detail_page.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({this.catalogService, super.key});

  final CatalogService? catalogService;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  static const _accentColor = Color(0xFF00B8D9);

  static const _categories = <DigitalContentCategory?>[
    null,
    DigitalContentCategory.movies,
    DigitalContentCategory.tvSeries,
    DigitalContentCategory.videos,
    DigitalContentCategory.documents,
    DigitalContentCategory.software,
    DigitalContentCategory.archives,
    DigitalContentCategory.music,
    DigitalContentCategory.otherFiles,
  ];

  late final _service = widget.catalogService ?? CatalogService();
  final _searchController = TextEditingController();
  List<DigitalContent> _contents = [];
  DigitalContentCategory? _selectedCategory;
  bool _loading = true;
  bool _usingSampleData = false;
  String? _error;
  String _query = '';
  int _requestVersion = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadContents());
  }

  @override
  void dispose() {
    _requestVersion++;
    _searchController.dispose();
    _service.close();
    super.dispose();
  }

  Future<void> _loadContents() async {
    final requestVersion = ++_requestVersion;
    final category = _selectedCategory;
    setState(() {
      _loading = true;
      _error = null;
      _usingSampleData = false;
    });

    try {
      final contents = await _service.fetchContents(category: category);
      if (!mounted || requestVersion != _requestVersion) return;
      setState(() {
        _contents = contents;
        _loading = false;
      });
    } catch (error) {
      debugPrint('Gagal memuat katalog Internet Archive: $error');
      if (!mounted || requestVersion != _requestVersion) return;
      setState(() {
        _contents = sampleDigitalCatalog
            .where((item) => category == null || item.category == category)
            .toList();
        _usingSampleData = true;
        _error = 'Internet Archive tidak dapat diakses. Katalog contoh ditampilkan; data ini bukan hasil API.';
        _loading = false;
      });
    }
  }

  List<DigitalContent> get _visibleContents {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _contents;
    return _contents.where((content) {
      final searchable = [
        content.title,
        content.description ?? '',
        content.category.label,
        content.genre ?? '',
        content.year ?? '',
        content.fileName ?? '',
        content.fileFormat ?? '',
        ...content.files.expand(
          (file) => [file.name, file.title ?? '', file.format ?? ''],
        ),
      ].join(' ').toLowerCase();
      return searchable.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return PageTheme(
      accentColor: _accentColor,
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final visible = _visibleContents;
          final featured = visible.isEmpty ? null : visible.first;
          final remaining = featured == null
              ? <DigitalContent>[]
              : visible.skip(1);
          return Scaffold(
            body: RefreshIndicator(
              onRefresh: _loadContents,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Jelajah',
                                      style: theme.textTheme.headlineSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Katalog media dan berkas digital',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Muat ulang katalog',
                                onPressed: _loading ? null : _loadContents,
                                icon: const Icon(Icons.refresh),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _query = value),
                            decoration: const InputDecoration(
                              hintText: 'Cari judul, kategori, atau tahun',
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 48,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final category = _categories[index];
                          final selected = category == _selectedCategory;
                          return ChoiceChip(
                            label: Text(category?.label ?? 'Semua'),
                            selected: selected,
                            onSelected: selected
                                ? null
                                : (_) {
                                    setState(
                                      () => _selectedCategory = category,
                                    );
                                    unawaited(_loadContents());
                                  },
                          );
                        },
                      ),
                    ),
                  ),
                  if (_error != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                        child: _CatalogFallbackBanner(
                          message: _error!,
                          onRetry: _loading ? null : _loadContents,
                        ),
                      ),
                    ),
                  if (_loading)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (visible.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyCatalog(
                        query: _query,
                        category: _selectedCategory,
                        onClearSearch: _query.isEmpty
                            ? null
                            : () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                      ),
                    )
                  else ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Pilihan untuk Anda',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              _usingSampleData ? 'CONTOH' : 'INTERNET ARCHIVE',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (featured != null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _FeaturedContent(
                            content: featured,
                            onTap: () => _openContent(featured),
                          ),
                        ),
                      ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                        child: Text(
                          'Katalog · ${visible.length} item',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 220,
                              mainAxisExtent: 258,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _ContentCard(
                            content: remaining.elementAt(index),
                            onTap: () =>
                                _openContent(remaining.elementAt(index)),
                          ),
                          childCount: remaining.length,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openContent(DigitalContent content) {
    Get.to(() => ContentDetailPage(content: content));
  }
}

class _FeaturedContent extends StatelessWidget {
  const _FeaturedContent({required this.content, required this.onTap});

  final DigitalContent content;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 190,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _CatalogImage(content: content, fit: BoxFit.cover),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.05),
                      Colors.black.withValues(alpha: 0.82),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _CategoryBadge(category: content.category),
                        if (content.isSampleData) ...[
                          const SizedBox(width: 7),
                          const _SamplePill(),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      content.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lihat detail dan tambahkan simulasi',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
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

class _ContentCard extends StatelessWidget {
  const _ContentCard({required this.content, required this.onTap});

  final DigitalContent content;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final previewFile = content.files.isEmpty ? null : content.files.first;
    final format = content.fileFormat ?? previewFile?.format;
    final fileSize = content.fileSize ?? previewFile?.fileSize;
    final metadata = [
      format,
      if (fileSize != null) formatFileSize(fileSize),
      content.year,
    ].whereType<String>().toList();
    if (metadata.isEmpty) metadata.add(content.source);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _CatalogImage(content: content, fit: BoxFit.cover),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: _CategoryBadge(category: content.category),
                  ),
                  if (content.isSampleData)
                    const Positioned(top: 8, right: 8, child: _SamplePill()),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    content.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    metadata.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogImage extends StatelessWidget {
  const _CatalogImage({required this.content, required this.fit});

  final DigitalContent content;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primaryContainer,
            theme.colorScheme.surfaceContainerHighest,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          _categoryIcon(content.category),
          size: 44,
          color: theme.colorScheme.primary,
        ),
      ),
    );
    if (content.thumbnailUrl == null || content.isSampleData) return fallback;
    return Image.network(
      content.thumbnailUrl!,
      fit: fit,
      errorBuilder: (_, _, _) => fallback,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return fallback;
      },
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.category});

  final DigitalContentCategory category;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(99),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    child: Text(
      category.label,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

class _SamplePill extends StatelessWidget {
  const _SamplePill();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.tertiaryContainer,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: Text(
        'SAMPEL',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onTertiaryContainer,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class _CatalogFallbackBanner extends StatelessWidget {
  const _CatalogFallbackBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.tertiaryContainer,
    child: ListTile(
      leading: Icon(
        Icons.wifi_off_outlined,
        color: Theme.of(context).colorScheme.onTertiaryContainer,
      ),
      title: Text(message),
      subtitle: const Text('Data contoh MagnetFlow · bukan data live'),
      trailing: IconButton(
        tooltip: 'Coba lagi',
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
      ),
    ),
  );
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog({
    required this.query,
    required this.category,
    required this.onClearSearch,
  });

  final String query;
  final DigitalContentCategory? category;
  final VoidCallback? onClearSearch;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            query.isNotEmpty ? Icons.search_off : Icons.inventory_2_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            query.isNotEmpty
                ? 'Tidak ada hasil untuk pencarian ini.'
                : category == DigitalContentCategory.otherFiles
                ? 'Internet Archive tidak menyediakan kategori generik untuk file lain.'
                : 'Tidak ada item pada kategori ${category?.label ?? 'ini'}.',
            textAlign: TextAlign.center,
          ),
          if (onClearSearch != null) ...[
            const SizedBox(height: 10),
            TextButton(
              onPressed: onClearSearch,
              child: const Text('Hapus pencarian'),
            ),
          ],
        ],
      ),
    ),
  );
}

IconData _categoryIcon(DigitalContentCategory category) => switch (category) {
  DigitalContentCategory.movies => Icons.movie_outlined,
  DigitalContentCategory.tvSeries => Icons.live_tv_outlined,
  DigitalContentCategory.videos => Icons.video_library_outlined,
  DigitalContentCategory.documents => Icons.description_outlined,
  DigitalContentCategory.software => Icons.apps_outlined,
  DigitalContentCategory.archives => Icons.folder_zip_outlined,
  DigitalContentCategory.music => Icons.music_note_outlined,
  DigitalContentCategory.otherFiles => Icons.insert_drive_file_outlined,
};
