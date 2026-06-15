import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../model/update_info.dart';
import '../service/update_service.dart';
import '../utils/app-colors.dart';
import 'button.dart';

/// Optional (non-mandatory) update prompt shown in a bottom sheet. The operator
/// can install now or dismiss. Mandatory updates use the blocking
/// AppUpdateScreen instead.
class UpdateSheet extends StatefulWidget {
  const UpdateSheet({super.key, required this.info});

  final UpdateInfo info;

  @override
  State<UpdateSheet> createState() => _UpdateSheetState();
}

class _UpdateSheetState extends State<UpdateSheet> {
  bool _downloading = false;
  double _progress = 0;
  String? _error;

  Future<void> _install() async {
    setState(() {
      _downloading = true;
      _error = null;
      _progress = 0;
    });
    try {
      await UpdateService.download(
        widget.info,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _downloading = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Version ${info.latestVersionName} is available',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: darkColor,
            ),
          ),
          const Gap(6),
          // Build-info + release notes scroll in the available space so a long
          // changelog never overflows the sheet or hides the buttons below.
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'You are on build ${info.currentVersionCode}. Update to build '
                    '${info.latestVersionCode} for the latest improvements.',
                    style: GoogleFonts.inter(fontSize: 13, color: Colors.black54),
                  ),
                  if (info.releaseNotes.isNotEmpty) ...[
                    const Gap(12),
                    Text(
                      info.releaseNotes,
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Gap(16),
          if (_downloading) ...[
            LinearProgressIndicator(value: _progress == 0 ? null : _progress),
            const Gap(8),
            Text(
              'Downloading ${(_progress * 100).toStringAsFixed(0)}%',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.black54),
            ),
          ] else ...[
            if (_error != null) ...[
              Text(
                _error!,
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  color: Colors.red.shade700,
                ),
              ),
              const Gap(12),
            ],
            Row(
              children: [
                Expanded(
                  child: Button(
                    onPressed: () => context.pop(),
                    text: 'Later',
                    outline: true,
                    colour: bgColour2,
                    darkColor: darkColor,
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: Button(
                    onPressed: _install,
                    text: _error != null ? 'Retry' : 'Install',
                  ),
                ),
              ],
            ),
          ],
          const Gap(12),
        ],
      ),
    );
  }
}
