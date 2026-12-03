import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/download_controller.dart';
import '../data/models/digital_content.dart';
import '../data/services/catalog_service.dart';
import '../utils/formatters.dart';
import '../widgets/page_theme.dart';

class ContentDetailPage extends StatefulWidget {
  const ContentDetailPage({required this.content, super.key});

  final DigitalContent content;

  @override
  State<ContentDetailPage> createState() => _ContentDetailPageState();
}

class _ContentDetailPageState extends State<ContentDetailPage> {
  static const _accentColor = Color(0xFF00B8D9);

  final _service = CatalogService();
  DigitalContentDetails? _details;
  DigitalContentFile? _selectedFile;
  bool _loading = true;
  bool _adding = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  @override
  void dispose() {
    _service.close();
    super.dispose();
  }

  Future<void> _loadDetails() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    if (widget.content.isSampleData) {
      final details = DigitalContentDetails(
        description: widget.content.description,
        genre: widget.content.genre,
        seriesTitle: widget.content.seriesTitle,
        season: widget.content.season,
        episode: widget.content.episode,
        files: widget.content.files,
      );
      if (!mounted) return;
      setState(() {
        _details = details;
        _selectedFile = details.files.isEmpty ? null : details.files.first;
        _loading = false;
      });
      return;
    }

    try {
      final details = await _service.fetchDetails(widget.content.id);
      if (!mounted) return;
      setState(() {
        _details = details;
        _selectedFile = details.files.isEmpty ? null : details.files.first;
        _loading = false;
      });
    } catch (error) {
      debugPrint('Gagal memuat detail item Internet Archive: $error');
      if (!mounted) return;
      setState(() {
        _error = 'Detail berkas tidak dapat dimuat. Anda tetap dapat menambahkan simulasi.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageTheme(
      accentColor: _accentColor,
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final content = widget.content;
          final details = _details;
          final description = details?.description ?? content.description;
          final genre = details?.genre ?? content.genre;
          final seriesTitle = details?.seriesTitle ?? content.seriesTitle;
          final season = details?.season ?? content.season;
          final episode = details?.episode ?? content.episode;
          final isSample = content.isSampleData;
          return Scaffold(
            appBar: AppBar(title: const Text('Detail konten')),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                _ContentPoster(content: content),
                const SizedBox(height: 18),
                if (isSample)
                  Align(
                    alignment: Alignment.center,
                    child: _SampleBadge(colorScheme: theme.colorScheme),
                  ),
                const SizedBox(height: 8),
                Text(
                  content.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Center(child: _CategoryBadge(category: content.category)),
                const SizedBox(height: 18),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          description ??
                              'Deskripsi tidak tersedia dari sumber.',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        _DetailRow('Kategori', content.category.label),
                        if (content.year != null)
                          _DetailRow('Tahun', content.year!),
                        if (genre != null) _DetailRow('Genre / subjek', genre),
                        if (seriesTitle != null)
                          _DetailRow('Serial', seriesTitle),
                        if (season != null) _DetailRow('Musim', season),
                        if (episode != null) _DetailRow('Episode', episode),
                        _DetailRow('Sumber', content.source),
                        if (details?.rights != null)
                          _DetailRow('Lisensi / hak', details!.rights!),
                        if (!isSample) ...[
                          const SizedBox(height: 8),
                          SelectableText(
                            'https://archive.org/details/${content.id}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (_error != null)
                  Card(
                    color: theme.colorScheme.errorContainer,
                    child: ListTile(
                      leading: const Icon(Icons.cloud_off_outlined),
                      title: Text(_error!),
                      trailing: IconButton(
                        tooltip: 'Coba lagi',
                        onPressed: _loading ? null : _loadDetails,
                        icon: const Icon(Icons.refresh),
                      ),
                    ),
                  ),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.all(22),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  _FilesSection(
                    files: details?.files ?? const [],
                    selectedFile: _selectedFile,
                    onSelected: (file) => setState(() => _selectedFile = file),
                    isSample: isSample,
                  ),
                const SizedBox(height: 12),
                Card(
                  color: theme.colorScheme.surfaceContainerLow,
                  child: const ListTile(
                    leading: Icon(Icons.info_outline),
                    title: Text('Unduhan tidak dilakukan'),
                    subtitle: Text(
                      'Tombol di bawah hanya membuat simulasi pada antrean MagnetFlow.',
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _adding ? null : _addToQueue,
                  icon: _adding
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_to_queue),
                  label: Text(
                    _adding
                        ? 'Menambahkan...'
                        : 'Tambahkan ke antrean simulasi',
                  ),
                ),
                if (!isSample)
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Text(
                      'Internet Archive memuat item dengan status hak yang beragam. '
                      'Periksa lisensi dan izin pada halaman sumber sebelum memakai '
                      'kontennya.',
                      textAlign: TextAlign.center,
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

  Future<void> _addToQueue() async {
    setState(() => _adding = true);
    try {
      final file = _selectedFile;
      final item = await Get.find<DownloadController>().addDownload(
        name: file?.name ?? widget.content.fileName ?? widget.content.title,
        description:
            _details?.description ??
            widget.content.description ??
            'Simulasi katalog ${widget.content.category.label.toLowerCase()}.',
        source: widget.content.isSampleData
            ? 'Data contoh MagnetFlow'
            : 'Internet Archive · ${widget.content.id}',
        fileSize: file?.fileSize ?? widget.content.fileSize,
      );
      if (mounted) {
        Get.snackbar(
          'Masuk antrean',
          '${item.name} ditambahkan sebagai simulasi.',
        );
      }
    } on Exception catch (error) {
      debugPrint('Gagal menambahkan konten ke antrean: $error');
      if (mounted) {
        Get.snackbar('Gagal menambahkan', 'Penyimpanan lokal tidak tersedia.');
      }
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }
}

class _ContentPoster extends StatelessWidget {
  const _ContentPoster({required this.content});

  final DigitalContent content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fallback = Container(
      color: theme.colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        _categoryIcon(content.category),
        size: 54,
        color: theme.colorScheme.primary,
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 230,
        child: content.thumbnailUrl == null || content.isSampleData
            ? fallback
            : Image.network(
                content.thumbnailUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return fallback;
                },
              ),
      ),
    );
  }
}

class _FilesSection extends StatelessWidget {
  const _FilesSection({
    required this.files,
    required this.selectedFile,
    required this.onSelected,
    required this.isSample,
  });

  final List<DigitalContentFile> files;
  final DigitalContentFile? selectedFile;
  final ValueChanged<DigitalContentFile> onSelected;
  final bool isSample;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Berkas tersedia',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        if (files.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                isSample
                    ? 'Tidak ada berkas contoh pada item ini.'
                    : 'Daftar berkas tidak tersedia dari API.',
              ),
            ),
          )
        else
          Card(
            child: Column(
              children: [
                for (var index = 0; index < files.length; index++) ...[
                  if (index > 0) const Divider(height: 1),
                  _FileTile(
                    file: files[index],
                    selected: files[index] == selectedFile,
                    onTap: () => onSelected(files[index]),
                  ),
                ],
              ],
            ),
          ),
        if (selectedFile?.downloadUrl != null) ...[
          const SizedBox(height: 10),
          Text('URL referensi', style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          SelectableText(
            selectedFile!.downloadUrl!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ],
    );
  }
}

class _FileTile extends StatelessWidget {
  const _FileTile({
    required this.file,
    required this.selected,
    required this.onTap,
  });

  final DigitalContentFile file;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final info = [
      if (file.format != null) file.format!,
      if (file.fileSize != null) formatFileSize(file.fileSize!),
      if (file.source != null) file.source!,
      if (file.isSampleData) 'Data contoh',
    ].join(' · ');
    return ListTile(
      onTap: onTap,
      selected: selected,
      leading: Icon(
        file.isEpisode ? Icons.play_circle_outline : Icons.insert_drive_file,
        color: selected ? theme.colorScheme.primary : null,
      ),
      title: Text(
        file.displayName,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: info.isEmpty ? null : Text(info),
      trailing: selected
          ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
          : const Icon(Icons.radio_button_unchecked),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.category});

  final DigitalContentCategory category;

  @override
  Widget build(BuildContext context) => Chip(
    avatar: Icon(_categoryIcon(category), size: 17),
    label: Text(category.label),
    visualDensity: VisualDensity.compact,
  );
}

class _SampleBadge extends StatelessWidget {
  const _SampleBadge({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: colorScheme.tertiaryContainer,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        'DATA CONTOH',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colorScheme.onTertiaryContainer,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        const SizedBox(width: 8),
        Expanded(child: SelectableText(value)),
      ],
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
