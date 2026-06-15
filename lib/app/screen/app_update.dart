import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';

import '../model/update_info.dart';
import '../service/update_service.dart';
import '../utils/app-colors.dart';
import '../widget/button.dart';

/// Full-screen, non-dismissible mandatory-update gate. Reached via
/// `router.go('/app-update', extra: info)` when the backend marks the build
/// mandatory (or a data route returned 426). The operator cannot use the app
/// until the new build is installed — there is no back-out and no "Later".
class AppUpdateScreen extends StatefulWidget {
  const AppUpdateScreen({super.key, this.info});

  /// The resolved update. When reached from a 426 redirect this is null and the
  /// screen resolves it itself.
  final UpdateInfo? info;

  @override
  State<AppUpdateScreen> createState() => _AppUpdateScreenState();
}

class _AppUpdateScreenState extends State<AppUpdateScreen> {
  UpdateInfo? _info;
  bool _downloading = false;
  double _progress = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    var info = widget.info ?? await UpdateService.check();
    if (!mounted) return;
    setState(() => _info = info);
    if (info != null) {
      await _download(info);
    }
  }

  Future<void> _download(UpdateInfo info) async {
    setState(() {
      _downloading = true;
      _error = null;
      _progress = 0;
    });
    try {
      await UpdateService.download(
        info,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      // The system installer takes over here.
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
    final info = _info;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: bgColour,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 16, 28, 20),
            child: Column(
              children: [
                // The release notes can be arbitrarily long, so the header and
                // notes scroll in this region while the action button below stays
                // pinned and reachable — this is a non-dismissible gate.
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Gap(36),
                        const Icon(Icons.system_update,
                            size: 64, color: primaryColour),
                        const Gap(24),
                        Text(
                          'Update required',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: darkColor,
                          ),
                        ),
                        const Gap(10),
                        Text(
                          info == null
                              ? 'Checking for the latest version…'
                              : 'A required update (version ${info.latestVersionName}) '
                                  'must be installed before you can continue.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                              fontSize: 13.5, color: Colors.black54),
                        ),
                        if (info != null && info.releaseNotes.isNotEmpty) ...[
                          const Gap(16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            // Cap the notes height and scroll within so a long
                            // changelog can never push the button off-screen.
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 240),
                              child: SingleChildScrollView(
                                child: Text(
                                  info.releaseNotes,
                                  style: GoogleFonts.inter(
                                    fontSize: 12.5,
                                    color: Colors.black87,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        const Gap(24),
                      ],
                    ),
                  ),
                ),
                const Gap(8),
                if (_downloading) ...[
                  LinearProgressIndicator(
                    value: _progress == 0 ? null : _progress,
                  ),
                  const Gap(10),
                  Text(
                    'Downloading ${(_progress * 100).toStringAsFixed(0)}%',
                    style: GoogleFonts.inter(fontSize: 12.5, color: Colors.black54),
                  ),
                ] else if (_error != null) ...[
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      color: Colors.red.shade700,
                    ),
                  ),
                  const Gap(16),
                  Button(
                    onPressed: () {
                      if (info != null) {
                        _download(info);
                      } else {
                        _start();
                      }
                    },
                    text: 'Retry',
                  ),
                ] else if (info != null) ...[
                  Button(
                    onPressed: () => _download(info),
                    text: 'Install now',
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
