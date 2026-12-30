import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/exchange_rate.dart';
import '../models/spa.dart';
import '../state/exchange_rate_controller.dart';
import '../state/spa_directory_controller.dart';
import '../theme/app_theme.dart';
import '../utils/external_links.dart';
import '../widgets/exchange_rate_card.dart';
import '../widgets/spa_artwork_banner.dart';

class SpaDetailScreen extends StatefulWidget {
  const SpaDetailScreen({
    super.key,
    required this.spa,
    required this.controller,
    this.exchangeController,
    this.pickCustomPhotoBytes,
  });

  final Spa spa;
  final SpaDirectoryController controller;
  final ExchangeRateController? exchangeController;
  final Future<Uint8List?> Function()? pickCustomPhotoBytes;

  @override
  State<SpaDetailScreen> createState() => _SpaDetailScreenState();
}

class _SpaDetailScreenState extends State<SpaDetailScreen> {
  static const List<String> _timingOptions = [
    'Flexible',
    'Today',
    'Evening',
    'Weekend',
  ];

  final Set<int> _selectedServiceIndices = <int>{};
  final ImagePicker _imagePicker = ImagePicker();
  int _pax = 1;
  String _preferredTiming = 'Flexible';
  int _transportAddOnRm = 0;
  String _therapistPref = 'Any';
  String _roomPref = 'Standard';

  Spa get spa => widget.spa;

  Future<void> _openNoteEditor() async {
    final controller = TextEditingController(
      text: widget.controller.noteFor(spa.id) ?? '',
    );
    final saved = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('My Private Spa Note'),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'e.g. Ask for therapist #12, quiet back room',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(controller.text),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    if (saved != null) {
      await widget.controller.setSpaNote(spa.id, saved);
    }
  }

  Future<void> _showReceptionistCardSheet() async {
    var pressure = 'Medium';
    final selectedFocus = <String>{'Neck & Shoulders'};
    final selectedPrefs = <String>{};
    final serviceSummary = _selectedServices.isEmpty
        ? 'Spa / Massage Session'
        : _selectedServices.map((s) => s.name).join(', ');
    final mins = _estimatedMinutes > 0 ? '$_estimatedMinutes min' : '60–90 min';

    const focusZhMap = {
      'Neck & Shoulders': '肩颈',
      'Lower Back': '下背部',
      'Feet & Calves': '足部与小腿',
    };
    const focusMsMap = {
      'Neck & Shoulders': 'leher & bahu',
      'Lower Back': 'pinggang / belakang bawah',
      'Feet & Calves': 'kaki & betis',
    };
    const prefZhMap = {
      'Gentle on Knees': '膝盖请轻按',
      'No Oil / Dry': '免油干按',
      'Warm Oil': '使用温热精油',
    };
    const prefMsMap = {
      'Gentle on Knees': 'elak tekan kuat di lutut',
      'No Oil / Dry': 'tanpa minyak',
      'Warm Oil': 'guna minyak suam',
    };

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surfaceCard,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final pressureZh = switch (pressure) {
              'Light' => '轻力',
              'Firm' => '大力',
              _ => '中等力度',
            };
            final pressureMs = switch (pressure) {
              'Light' => 'Tekanan ringan',
              'Firm' => 'Tekanan kuat',
              _ => 'Tekanan sederhana',
            };
            final roomZh = _roomPref == 'Private / Lockable'
                ? '独立/可锁包厢'
                : '标准房间';
            final roomMs = _roomPref == 'Private / Lockable'
                ? 'Bilik peribadi berkunci'
                : 'Bilik biasa';

            final focusEn = selectedFocus.isEmpty
                ? ''
                : ' Focus: ${selectedFocus.join(', ')}.';
            final focusZh = selectedFocus.isEmpty
                ? ''
                : ' 重点部位：${selectedFocus.map((f) => focusZhMap[f] ?? f).join('、')}。';
            final focusMs = selectedFocus.isEmpty
                ? ''
                : ' Fokus: ${selectedFocus.map((f) => focusMsMap[f] ?? f).join(', ')}.';

            final prefEn = selectedPrefs.isEmpty
                ? ''
                : ' Notes: ${selectedPrefs.join(', ')}.';
            final prefZh = selectedPrefs.isEmpty
                ? ''
                : ' 备注：${selectedPrefs.map((p) => prefZhMap[p] ?? p).join('、')}。';
            final prefMs = selectedPrefs.isEmpty
                ? ''
                : ' Nota: ${selectedPrefs.map((p) => prefMsMap[p] ?? p).join(', ')}.';

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Show Receptionist (EN / 中文 / BM)',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: ['Light', 'Medium', 'Firm'].map((level) {
                          return ChoiceChip(
                            label: Text('$level pressure'),
                            selected: pressure == level,
                            onSelected: (_) =>
                                setSheetState(() => pressure = level),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Focus Areas',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: focusZhMap.keys.map((area) {
                          final active = selectedFocus.contains(area);
                          return FilterChip(
                            key: ValueKey('counter-focus-$area'),
                            label: Text(area),
                            selected: active,
                            onSelected: (_) {
                              setSheetState(() {
                                if (active) {
                                  selectedFocus.remove(area);
                                } else {
                                  selectedFocus.add(area);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Avoid / Oil Preference',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: prefZhMap.keys.map((pref) {
                          final active = selectedPrefs.contains(pref);
                          return FilterChip(
                            key: ValueKey('counter-pref-$pref'),
                            label: Text(pref),
                            selected: active,
                            onSelected: (_) {
                              setSheetState(() {
                                if (active) {
                                  selectedPrefs.remove(pref);
                                } else {
                                  selectedPrefs.add(pref);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      _CounterLangCard(
                        lang: 'English',
                        body:
                            'Hi, we would like: $serviceSummary ($mins) for $_pax pax. Pressure: $pressure. Room: $_roomPref.$focusEn$prefEn Pay per visit, please.',
                      ),
                      const SizedBox(height: 8),
                      _CounterLangCard(
                        lang: '中文',
                        body:
                            '您好，我们需要 $_pax 位：$serviceSummary（$mins）。力度：$pressureZh。房间：$roomZh。$focusZh$prefZh单次付费，谢谢。',
                      ),
                      const SizedBox(height: 8),
                      _CounterLangCard(
                        lang: 'Bahasa Melayu',
                        body:
                            'Hai, kami mahu: $serviceSummary ($mins) untuk $_pax orang. $pressureMs. $roomMs.$focusMs$prefMs Bayar setiap sesi, terima kasih.',
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<SpaServiceItem> get _selectedServices {
    final indices = _selectedServiceIndices.toList()..sort();
    return indices.map((i) => spa.services[i]).toList(growable: false);
  }

  int get _perGuestPriceRm =>
      _selectedServices.fold(0, (sum, item) => sum + item.priceRm);

  int get _estimatedMinutes =>
      _selectedServices.fold(0, (sum, item) => sum + item.durationMinutes);

  int get _estimatedPriceRm => _perGuestPriceRm * _pax;

  int get _allInEstimatedPriceRm => _estimatedPriceRm + _transportAddOnRm;

  void _setPax(int value) {
    final next = value.clamp(1, 4);
    if (_pax == next) return;
    setState(() {
      _pax = next;
    });
  }

  void _toggleService(int index) {
    setState(() {
      if (_selectedServiceIndices.contains(index)) {
        _selectedServiceIndices.remove(index);
      } else {
        _selectedServiceIndices.add(index);
      }
    });
  }

  Future<Uint8List?> _defaultPickGalleryPhotoBytes() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 78,
    );
    if (picked == null) return null;
    return picked.readAsBytes();
  }

  Future<void> _pickAndSaveGalleryPhoto() async {
    try {
      final bytes = widget.pickCustomPhotoBytes != null
          ? await widget.pickCustomPhotoBytes!()
          : await _defaultPickGalleryPhotoBytes();
      if (bytes == null || !mounted) return;
      final saved = await widget.controller.setCustomPhotoBytes(spa.id, bytes);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              saved
                  ? 'Custom photo saved for ${spa.name}.'
                  : 'Image is empty or exceeds 1.5 MB limit.',
            ),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not access photo gallery on this device.'),
          ),
        );
    }
  }

  Future<void> _promptCustomPhotoUrl() async {
    final urlController = TextEditingController(
      text: widget.controller.customPhotoUrlFor(spa.id) ?? '',
    );
    final submittedUrl = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Custom Photo URL'),
          content: TextField(
            controller: urlController,
            keyboardType: TextInputType.url,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'https://example.com/spa-photo.jpg',
              labelText: 'HTTPS image link',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(urlController.text.trim()),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    urlController.dispose();

    if (submittedUrl == null || !mounted) return;
    final ok = await widget.controller.setCustomPhotoUrl(spa.id, submittedUrl);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'Custom photo URL saved for ${spa.name}.'
                : 'Please enter a valid https:// image URL.',
          ),
        ),
      );
  }

  Future<void> _openCustomPhotoSheet() async {
    final hasCustom = widget.controller.hasCustomPhoto(spa.id);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surfaceCard,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Custom Spa Photo',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Saved on this device alongside Google Places photos for ${spa.name}.',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.emerald,
                  ),
                  title: const Text(
                    'Choose from Gallery',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Pick a custom photo from your device'),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await _pickAndSaveGalleryPhoto();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.link_rounded,
                    color: AppColors.emerald,
                  ),
                  title: const Text(
                    'Paste HTTPS Photo URL',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Link a hosted https:// spa photo'),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await _promptCustomPhotoUrl();
                  },
                ),
                if (hasCustom)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.terracotta,
                    ),
                    title: const Text(
                      'Remove Custom Photo',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.terracotta,
                      ),
                    ),
                    onTap: () async {
                      Navigator.of(sheetContext).pop();
                      await widget.controller.clearCustomPhoto(spa.id);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Listenable listenable = widget.exchangeController != null
        ? Listenable.merge([widget.controller, widget.exchangeController!])
        : widget.controller;

    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final fx =
            widget.exchangeController?.snapshot ??
            const ExchangeRateSnapshot(
              sgdToMyr: ExchangeRateSnapshot.defaultSgdToMyr,
            );
        final isFavorite = widget.controller.isFavorite(spa.id);
        final isOpen = spa.isOpenAt();
        final heroPhotoUrl = widget.controller.resolvedPhotoUrlFor(spa);
        final heroPhotoBytes = widget.controller.customPhotoBytesFor(spa.id);
        if (heroPhotoBytes == null &&
            heroPhotoUrl == null &&
            spa.photoResourceName != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.controller.ensurePhotoLoaded(spa);
          });
        }

        final quickActions = <Widget>[
          Expanded(
            child: _QuickActionButton(
              icon: Icons.directions_rounded,
              label: 'Directions',
              onTap: () => ExternalLinks.openDirections(context, spa),
            ),
          ),
          if (spa.hasPhone) ...[
            const SizedBox(width: 8),
            Expanded(
              child: _QuickActionButton(
                icon: Icons.call_outlined,
                label: 'Call',
                onTap: () => ExternalLinks.callSpa(context, spa),
              ),
            ),
          ],
          if (spa.hasWhatsApp) ...[
            const SizedBox(width: 8),
            Expanded(
              child: _QuickActionButton(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'WhatsApp',
                onTap: () => ExternalLinks.openWhatsApp(
                  context,
                  spa,
                  selectedServices: _selectedServices,
                ),
              ),
            ),
          ] else if (spa.hasWebsite) ...[
            const SizedBox(width: 8),
            Expanded(
              child: _QuickActionButton(
                icon: Icons.language_rounded,
                label: 'Website',
                onTap: () => ExternalLinks.openWebsite(context, spa),
              ),
            ),
          ],
          const SizedBox(width: 8),
          Expanded(
            child: _QuickActionButton(
              icon: Icons.map_outlined,
              label: 'On Map',
              onTap: () {
                Navigator.of(context).pop();
                widget.controller.focusSpaOnMap(spa);
              },
            ),
          ),
        ];

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                backgroundColor: spa.accentColor,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.94),
                    shape: const CircleBorder(),
                    elevation: 2,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: AppColors.ink,
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.94),
                      shape: const CircleBorder(),
                      elevation: 2,
                      child: IconButton(
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                        ),
                        color: isFavorite ? AppColors.heartRose : AppColors.ink,
                        tooltip: isFavorite
                            ? 'Remove from saved'
                            : 'Save to favorites',
                        onPressed: () =>
                            widget.controller.toggleFavorite(spa.id),
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: SpaArtworkBanner(
                    spa: spa,
                    imageUrl: heroPhotoUrl,
                    imageBytes: heroPhotoBytes,
                    height: 240,
                    borderRadius: BorderRadius.zero,
                    showAreaBadge: true,
                    showFeaturedRibbon: true,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            spa.name,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isOpen
                                ? AppColors.openGreenSoft
                                : AppColors.closedSlateSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            isOpen ? 'Open Now' : 'Closed',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isOpen
                                  ? AppColors.openGreen
                                  : AppColors.closedSlate,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Overview Trio Stats Card
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _StatPill(
                              label: 'Rating',
                              value: '★ ${spa.rating.toStringAsFixed(1)}',
                              sub: '${spa.reviewCount} reviews',
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 34,
                            color: AppColors.border,
                          ),
                          Expanded(
                            child: _StatPill(
                              label: 'Hours',
                              value: spa.openTime.isEmpty
                                  ? (isOpen ? 'Open' : 'Check Maps')
                                  : spa.openTime,
                              sub: spa.closeTime.isEmpty
                                  ? 'Live status'
                                  : 'until ${spa.closeTime == '00:00' ? '12 AM' : spa.closeTime}',
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 34,
                            color: AppColors.border,
                          ),
                          Expanded(
                            child: _StatPill(
                              label: 'Price',
                              value: 'RM ${spa.minPriceRm}+',
                              sub:
                                  '≈ S\$ ${fx.formatSgdFromMyr(spa.minPriceRm, decimals: 0)} • ${spa.priceTier}',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Quick Actions Row
                    Row(children: quickActions),
                    const SizedBox(height: 16),
                    // Location Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.emeraldSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.place_outlined,
                                color: AppColors.emerald,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${spa.area} • ${spa.neighborhood}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    spa.address,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.muted,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.emeraldSoft,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      spa.recommendedCrossingLabel,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.emerald,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'About this sanctuary',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      spa.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.ink.withValues(alpha: 0.86),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: spa.highlights.map((highlight) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.emeraldSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.spa_outlined,
                                size: 14,
                                color: AppColors.emerald,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  highlight,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.emerald,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    if (spa.shuttleInfo != null ||
                        spa.parkingInfo != null ||
                        spa.nearbyPairings.isNotEmpty ||
                        spa.payPerVisit) ...[
                      const SizedBox(height: 16),
                      Container(
                        key: const ValueKey('detail-trust-card'),
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const Text(
                                  'Getting There & Trust',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                                if (spa.payPerVisit)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.openGreenSoft,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Text(
                                      'Pay-per-visit',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.openGreen,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              key: const ValueKey('detail-payment-badges'),
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                const _PaymentReadinessBadge(
                                  icon: Icons.qr_code_2_rounded,
                                  label: 'DuitNow / TNG QR',
                                ),
                                _PaymentReadinessBadge(
                                  icon:
                                      spa.isIndoorOrMall ||
                                          spa.minPriceRm >= 100
                                      ? Icons.credit_card_rounded
                                      : Icons.payments_outlined,
                                  label:
                                      spa.isIndoorOrMall ||
                                          spa.minPriceRm >= 100
                                      ? 'Card & Cash'
                                      : 'Cash Preferred',
                                ),
                                const _PaymentReadinessBadge(
                                  icon: Icons.savings_outlined,
                                  label: 'RM 30–50 Cash',
                                ),
                              ],
                            ),
                            if (spa.shuttleInfo != null) ...[
                              const SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.airport_shuttle_outlined,
                                    size: 16,
                                    color: AppColors.emerald,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      spa.shuttleInfo!,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (spa.parkingInfo != null) ...[
                              const SizedBox(height: 6),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.local_parking_outlined,
                                    size: 16,
                                    color: AppColors.emerald,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      spa.parkingInfo!,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            if (spa.nearbyPairings.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Text(
                                    'Nearby:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                  ...spa.nearbyPairings.map(
                                    (place) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.sageMist,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        place,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.emerald,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Container(
                      key: const ValueKey('detail-note-card'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.edit_note_rounded,
                                size: 18,
                                color: AppColors.emerald,
                              ),
                              const SizedBox(width: 6),
                              const Expanded(
                                child: Text(
                                  'My Private Note (on-device)',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(44, 44),
                                ),
                                onPressed: _openNoteEditor,
                                child: Text(
                                  widget.controller.noteFor(spa.id) == null
                                      ? 'Add Note'
                                      : 'Edit',
                                ),
                              ),
                            ],
                          ),
                          Text(
                            widget.controller.noteFor(spa.id) ?? 'Save your preferred therapist #, room, or tip reminder locally.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: widget.controller.noteFor(spa.id) == null
                                  ? AppColors.muted
                                  : AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      key: const ValueKey('detail-visited-card'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    widget.controller.isVisited(spa.id)
                                        ? Icons.verified_rounded
                                        : Icons.verified_outlined,
                                    size: 17,
                                    color: widget.controller.isVisited(spa.id)
                                        ? AppColors.emerald
                                        : AppColors.muted,
                                  ),
                                  const SizedBox(width: 6),
                                  const Flexible(
                                    child: Text(
                                      'My Visit Log (on-device)',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              FilledButton.tonalIcon(
                                key: const ValueKey('detail-visited-btn'),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(44, 44),
                                  backgroundColor:
                                      widget.controller.isVisited(spa.id)
                                      ? AppColors.emeraldSoft
                                      : AppColors.sageMist,
                                  foregroundColor:
                                      widget.controller.isVisited(spa.id)
                                      ? AppColors.emerald
                                      : AppColors.ink,
                                ),
                                onPressed: () =>
                                    widget.controller.toggleVisited(spa.id),
                                icon: Icon(
                                  widget.controller.isVisited(spa.id)
                                      ? Icons.check_circle_rounded
                                      : Icons.add_task_rounded,
                                  size: 16,
                                ),
                                label: Text(
                                  widget.controller.isVisited(spa.id)
                                      ? 'Visited'
                                      : 'Mark Visited',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'Your rating:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.muted,
                                ),
                              ),
                              ...List.generate(5, (idx) {
                                final star = idx + 1;
                                final current =
                                    widget.controller.personalRatingFor(
                                      spa.id,
                                    ) ??
                                    0;
                                final active = star <= current;
                                return IconButton(
                                  key: ValueKey('detail-star-$star'),
                                  tooltip: 'Rate $star stars',
                                  constraints: const BoxConstraints(
                                    minWidth: 44,
                                    minHeight: 44,
                                  ),
                                  padding: EdgeInsets.zero,
                                  onPressed: () =>
                                      widget.controller.setPersonalRating(
                                        spa.id,
                                        current == star ? null : star,
                                      ),
                                  icon: Icon(
                                    active
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    size: 22,
                                    color: active
                                        ? AppColors.goldWarm
                                        : AppColors.muted,
                                  ),
                                );
                              }),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (spa.isFromGooglePlaces ||
                        spa.photoAttribution != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.photo_camera_outlined,
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                spa.photoAttribution != null &&
                                        spa.photoAttribution!.isNotEmpty
                                    ? 'Photo by ${spa.photoAttribution} • Google'
                                    : 'Listing & photos via Google Places',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            spa.photoResourceNames.isNotEmpty
                                ? 'Photos & Google Gallery'
                                : 'Photos',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _openCustomPhotoSheet,
                            icon: Icon(
                              widget.controller.hasCustomPhoto(spa.id)
                                  ? Icons.edit_outlined
                                  : Icons.add_a_photo_outlined,
                              size: 17,
                            ),
                            label: Text(
                              widget.controller.hasCustomPhoto(spa.id)
                                  ? 'Edit Photo'
                                  : 'Add Custom Photo',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Builder(
                      builder: (context) {
                        final customBytes = widget.controller
                            .customPhotoBytesFor(spa.id);
                        final customUrl = widget.controller.customPhotoUrlFor(
                          spa.id,
                        );
                        final assetPaths = spa.allBundledAssetImages;
                        final googleNames = spa.photoResourceNames;

                        final tiles = <Widget>[
                          if (customBytes != null)
                            _PhotoTile(
                              badge: 'Custom',
                              accentColor: spa.accentColor,
                              onTap: _openCustomPhotoSheet,
                              child: Image.memory(
                                customBytes,
                                width: 132,
                                height: 92,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Center(
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                    color: spa.accentColor,
                                  ),
                                ),
                              ),
                            )
                          else if (customUrl != null)
                            _PhotoTile(
                              badge: 'Custom',
                              accentColor: spa.accentColor,
                              onTap: _openCustomPhotoSheet,
                              child: Image.network(
                                customUrl,
                                width: 132,
                                height: 92,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Center(
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                    color: spa.accentColor,
                                  ),
                                ),
                              ),
                            ),
                          ...assetPaths.map(
                            (assetPath) => _PhotoTile(
                              badge: 'Local',
                              accentColor: spa.accentColor,
                              child: Image.asset(
                                assetPath,
                                width: 132,
                                height: 92,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Center(
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                    color: spa.accentColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          ...googleNames.map((resourceName) {
                            final url = widget.controller
                                .resolvedPhotoUrlForResource(resourceName);
                            if (url == null) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                widget.controller.ensurePhotoResourceLoaded(
                                  resourceName,
                                );
                              });
                            }
                            return _PhotoTile(
                              badge: 'Google',
                              accentColor: spa.accentColor,
                              child: url != null
                                  ? Image.network(
                                      url,
                                      width: 132,
                                      height: 92,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Center(
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                          color: spa.accentColor,
                                        ),
                                      ),
                                    )
                                  : Center(
                                      child: Icon(
                                        Icons.photo_outlined,
                                        color: spa.accentColor,
                                      ),
                                    ),
                            );
                          }),
                        ];

                        if (tiles.isEmpty) {
                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: _openCustomPhotoSheet,
                            child: Container(
                              height: 82,
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceCard,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.emeraldSoft,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.add_photo_alternate_outlined,
                                      color: AppColors.emerald,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Add a custom spa photo',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Upload from phone gallery or paste HTTPS link',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.muted,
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

                        return SizedBox(
                          height: 92,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: tiles.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 10),
                            itemBuilder: (_, index) => tiles[index],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Treatment Menu',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                              const Text(
                                'Indicative menu guide — confirm final rates with outlet',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.terracottaSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Tap to estimate visit',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.terracottaInk,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.sageMist,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.group_outlined,
                                size: 16,
                                color: AppColors.emerald,
                              ),
                              const SizedBox(width: 6),
                              const Expanded(
                                child: Text(
                                  'Party size & preferred time',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                              Text(
                                _pax == 1 ? '1 guest' : '$_pax guests',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.emerald,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [1, 2, 3, 4]
                                .map((count) {
                                  final selected = _pax == count;
                                  return ChoiceChip(
                                    label: Text('$count pax'),
                                    selected: selected,
                                    showCheckmark: false,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.padded,
                                    labelStyle: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? Colors.white
                                          : AppColors.ink,
                                    ),
                                    selectedColor: AppColors.emerald,
                                    backgroundColor: AppColors.surfaceCard,
                                    onSelected: (_) => _setPax(count),
                                  );
                                })
                                .toList(growable: false),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _timingOptions
                                .map((timing) {
                                  final selected = _preferredTiming == timing;
                                  return ChoiceChip(
                                    label: Text(timing),
                                    selected: selected,
                                    showCheckmark: false,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.padded,
                                    labelStyle: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: selected
                                          ? Colors.white
                                          : AppColors.ink,
                                    ),
                                    selectedColor: AppColors.terracottaInk,
                                    backgroundColor: AppColors.surfaceCard,
                                    onSelected: (_) {
                                      setState(() {
                                        _preferredTiming = timing;
                                      });
                                    },
                                  );
                                })
                                .toList(growable: false),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'Ride:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.muted,
                                ),
                              ),
                              ...[0, 15, 30].map((fareRm) {
                                final selected = _transportAddOnRm == fareRm;
                                final label = fareRm == 0
                                    ? 'No ride'
                                    : '+RM $fareRm Grab/Bus';
                                return ChoiceChip(
                                  key: ValueKey('trip-ride-$fareRm'),
                                  label: Text(label),
                                  selected: selected,
                                  showCheckmark: false,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.padded,
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.ink,
                                  ),
                                  selectedColor: AppColors.emerald,
                                  backgroundColor: AppColors.surfaceCard,
                                  onSelected: (_) {
                                    setState(() {
                                      _transportAddOnRm = fareRm;
                                    });
                                  },
                                );
                              }),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'Therapist:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.muted,
                                ),
                              ),
                              ...['Any', 'Female', 'Male'].map((pref) {
                                final selected = _therapistPref == pref;
                                return ChoiceChip(
                                  key: ValueKey('therapist-$pref'),
                                  label: Text(pref),
                                  selected: selected,
                                  showCheckmark: false,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.padded,
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.ink,
                                  ),
                                  selectedColor: AppColors.emerald,
                                  backgroundColor: AppColors.surfaceCard,
                                  onSelected: (_) {
                                    setState(() => _therapistPref = pref);
                                  },
                                );
                              }),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'Room:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.muted,
                                ),
                              ),
                              ...['Standard', 'Private / Lockable'].map((room) {
                                final selected = _roomPref == room;
                                return ChoiceChip(
                                  key: ValueKey('room-$room'),
                                  label: Text(room),
                                  selected: selected,
                                  showCheckmark: false,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.padded,
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.ink,
                                  ),
                                  selectedColor: AppColors.terracottaInk,
                                  backgroundColor: AppColors.surfaceCard,
                                  onSelected: (_) {
                                    setState(() => _roomPref = room);
                                  },
                                );
                              }),
                            ],
                          ),
                          if (_estimatedMinutes > 0 &&
                              !spa.fitsBeforeClose(_estimatedMinutes)) ...[
                            const SizedBox(height: 8),
                            Container(
                              key: const ValueKey('detail-cutoff-warning'),
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.terracottaSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Check last start time — $_estimatedMinutes min session may run past ${spa.hoursLabel}.',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.terracottaInk,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                key: const ValueKey('detail-counter-card-btn'),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                ),
                                onPressed: _showReceptionistCardSheet,
                                icon: const Icon(
                                  Icons.translate_rounded,
                                  size: 17,
                                ),
                                label: const Text(
                                  'Show Counter Card (EN / 中文 / BM)',
                                ),
                              ),
                              OutlinedButton.icon(
                                key: const ValueKey('detail-calendar-btn'),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                ),
                                onPressed: () =>
                                    ExternalLinks.openCalendarReminder(
                                      context,
                                      spa,
                                      selectedServices: _selectedServices,
                                      pax: _pax,
                                      preferredTiming: _preferredTiming,
                                    ),
                                icon: const Icon(
                                  Icons.event_available_rounded,
                                  size: 17,
                                ),
                                label: const Text('Add to Google Calendar'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(spa.services.length, (index) {
                      final service = spa.services[index];
                      final selected = _selectedServiceIndices.contains(index);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: selected
                              ? AppColors.emeraldSoft
                              : AppColors.surfaceCard,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(
                              color: selected
                                  ? AppColors.emerald
                                  : AppColors.border,
                              width: selected ? 1.5 : 1,
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _toggleService(index),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    selected
                                        ? Icons.check_circle_rounded
                                        : Icons.add_circle_outline_rounded,
                                    color: selected
                                        ? AppColors.emerald
                                        : AppColors.muted,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          service.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14.5,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          service.description,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: AppColors.muted,
                                            height: 1.35,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.terracottaSoft,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            '${service.durationMinutes} min',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.terracottaInk,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'RM ${service.priceRm}',
                                        style: const TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.emerald,
                                        ),
                                      ),
                                      Text(
                                        '≈ S\$ ${fx.formatSgdFromMyr(service.priceRm, decimals: 0)}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.muted,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ]),
                ),
              ),
            ],
          ),
          bottomNavigationBar: _selectedServiceIndices.isEmpty
              ? null
              : SafeArea(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceCard,
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: widget.exchangeController != null
                              ? () => showExchangeRateConverterSheet(
                                  context,
                                  widget.exchangeController!,
                                  initialAmount: _allInEstimatedPriceRm
                                      .toDouble(),
                                  startMyrToSgd: true,
                                )
                              : null,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 230),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_selectedServiceIndices.length} selected • $_estimatedMinutes min${_pax > 1 ? ' • $_pax pax' : ''}${_preferredTiming == 'Flexible' ? '' : ' • $_preferredTiming'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Est. RM $_allInEstimatedPriceRm',
                                  key: const ValueKey('detail-est-rm'),
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.emerald,
                                  ),
                                ),
                                Text(
                                  _pax > 1
                                      ? '≈ S\$ ${fx.formatSgdFromMyr(_allInEstimatedPriceRm)} (RM $_perGuestPriceRm/pax • S\$ ${fx.formatSgdFromMyr(_allInEstimatedPriceRm / _pax)}/pax)'
                                      : _transportAddOnRm > 0
                                      ? '≈ S\$ ${fx.formatSgdFromMyr(_allInEstimatedPriceRm)} (incl. RM $_transportAddOnRm ride)'
                                      : '≈ S\$ ${fx.formatSgdFromMyr(_allInEstimatedPriceRm)} (1 SGD = RM ${fx.sgdToMyr.toStringAsFixed(2)})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.muted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Copy booking inquiry',
                              constraints: const BoxConstraints(
                                minWidth: 44,
                                minHeight: 44,
                              ),
                              padding: EdgeInsets.zero,
                              onPressed: () async {
                                final msg = ExternalLinks.buildInquiryMessage(
                                  spa,
                                  selectedServices: _selectedServices,
                                  pax: _pax,
                                  preferredTiming: _preferredTiming,
                                  estimatedTotalRm: _estimatedPriceRm,
                                  exchangeRate: fx,
                                  therapistPreference: _therapistPref,
                                  roomPreference: _roomPref,
                                );
                                await Clipboard.setData(
                                  ClipboardData(text: msg),
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Booking inquiry copied to clipboard.',
                                      ),
                                    ),
                                  );
                              },
                              icon: const Icon(
                                Icons.content_copy_rounded,
                                size: 18,
                                color: AppColors.emerald,
                              ),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                minimumSize: const Size(0, 36),
                              ),
                              onPressed: () {
                                setState(() {
                                  _selectedServiceIndices.clear();
                                });
                              },
                              child: const Text('Clear'),
                            ),
                            const SizedBox(width: 4),
                            FilledButton.icon(
                              onPressed: () => ExternalLinks.inquireOrContact(
                                context,
                                spa,
                                selectedServices: _selectedServices,
                                pax: _pax,
                                preferredTiming: _preferredTiming,
                                estimatedTotalRm: _estimatedPriceRm,
                                exchangeRate: fx,
                                therapistPreference: _therapistPref,
                                roomPreference: _roomPref,
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.emerald,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 11,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: Icon(
                                spa.hasWhatsApp
                                    ? Icons.chat_rounded
                                    : spa.hasWebsite
                                    ? Icons.language_rounded
                                    : spa.hasPhone
                                    ? Icons.call_rounded
                                    : Icons.directions_rounded,
                                size: 17,
                              ),
                              label: Text(
                                spa.hasWhatsApp
                                    ? 'Inquire'
                                    : spa.hasWebsite
                                    ? 'Book Online'
                                    : spa.hasPhone
                                    ? 'Call'
                                    : 'Maps',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.sub,
  });

  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: const BoxDecoration(
                  color: AppColors.emeraldSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: AppColors.emerald),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.badge,
    required this.accentColor,
    required this.child,
    this.onTap,
  });

  final String badge;
  final Color accentColor;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 132,
          height: 92,
          color: accentColor.withValues(alpha: 0.14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              child,
              Positioned(
                left: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.58),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CounterLangCard extends StatelessWidget {
  const _CounterLangCard({required this.lang, required this.body});

  final String lang;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.linen,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lang,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.emerald,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.ink,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentReadinessBadge extends StatelessWidget {
  const _PaymentReadinessBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.sageMist,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.emerald),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
