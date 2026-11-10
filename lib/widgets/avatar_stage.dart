import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../services/avatar_server.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_text.dart';
import '../services/avatar_controller.dart';

enum _StagePhase { loading, ready, failed }

class AvatarStage extends StatefulWidget {
  const AvatarStage({super.key, this.avatar});

  final AvatarController? avatar;

  @override
  State<AvatarStage> createState() => _AvatarStageState();
}

class _AvatarStageState extends State<AvatarStage> {
  _StagePhase _phase = _StagePhase.loading;

  void _setPhase(_StagePhase phase) {
    if (mounted) setState(() => _phase = phase);
  }

  @override
  Widget build(BuildContext context) {
    final covered = _phase != _StagePhase.ready;
    final failed = _phase == _StagePhase.failed;

    return Stack(
      children: [
        InAppWebView(
          onReceivedError: (_, request, error) => debugPrint(
            '[avatar] load error ${request.url}: ${error.description}',
          ),
          onReceivedHttpError: (_, request, response) => debugPrint(
            '[avatar] HTTP ${response.statusCode} for ${request.url}',
          ),
          initialUrlRequest: URLRequest(
            url: WebUri('${AvatarServer.origin}/web/index.html'),
          ),
          initialSettings: InAppWebViewSettings(
            transparentBackground: true,
            supportZoom: false,
            isInspectable: kDebugMode,
          ),
          onWebViewCreated: (controller) {
            widget.avatar?.attach(controller);
            controller.addJavaScriptHandler(
              handlerName: 'avatarReady',
              callback: (_) => _setPhase(_StagePhase.ready),
            );
            controller.addJavaScriptHandler(
              handlerName: 'avatarError',
              callback: (args) {
                debugPrint('[avatar] load error: $args');
                _setPhase(_StagePhase.failed);
              },
            );
            controller.addJavaScriptHandler(
              handlerName: 'signDone',
              callback: (_) => widget.avatar?.onSignDone?.call(),
            );
          },
          onConsoleMessage: (_, message) =>
              debugPrint('[avatar] ${message.message}'),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: covered ? 1 : 0,
              duration: AppMotion.medium,
              curve: AppMotion.curve,
              child: ColoredBox(
                color: AppColors.paper,
                child: Center(
                  child: Text(
                    failed ? 'AVATAR FAILED TO LOAD' : 'PREPARING AVATAR',
                    style: AppText.label.copyWith(
                      color: failed ? AppColors.copper : AppColors.inkSoft,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
