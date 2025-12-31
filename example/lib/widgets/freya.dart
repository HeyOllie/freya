import 'package:flutter/material.dart';
import 'package:freya_example/controllers/freya.dart';
import 'package:provider/provider.dart';

/// Example widget demonstrating Freya audio analysis.
class FreyaExampleWidget extends StatelessWidget {
  /// Creates a new [FreyaExampleWidget] instance.
  const FreyaExampleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FreyaExampleController>(
      builder:
          (
            BuildContext context,
            FreyaExampleController freyaExampleController,
            Widget? child,
          ) {
            if (!freyaExampleController.isInitialized) {
              return Scaffold(
                appBar: _buildAppBar(freyaExampleController),
                body: const Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            return Scaffold(
              appBar: _buildAppBar(freyaExampleController),
              body: _buildBody(freyaExampleController),
              floatingActionButton: _buildFloatingActionButton(
                freyaExampleController,
              ),
            );
          },
    );
  }

  /// Builds the app bar.
  ///
  /// - [freyaExampleController]: The controller instance.
  ///
  /// Returns an [AppBar] widget.
  AppBar _buildAppBar(FreyaExampleController freyaExampleController) {
    return AppBar(
      title: const Text('Freya Example'),
    );
  }

  /// Builds the floating action button.
  ///
  /// - [freyaExampleController]: The controller instance.
  ///
  /// Returns a [FloatingActionButton] widget.
  FloatingActionButton _buildFloatingActionButton(
    FreyaExampleController freyaExampleController,
  ) {
    return FloatingActionButton(
      onPressed: () async {
        if (freyaExampleController.isMicRecorderStreaming) {
          await freyaExampleController.pause();
        } else {
          await freyaExampleController.stream();
        }
      },
      child: freyaExampleController.isMicRecorderStreaming
          ? const Icon(Icons.pause)
          : const Icon(Icons.play_arrow),
    );
  }

  /// Builds the body content.
  ///
  /// - [freyaExampleController]: The controller instance.
  ///
  /// Returns a [Widget] containing the body content.
  Widget _buildBody(FreyaExampleController freyaExampleController) {
    return ListView(
      shrinkWrap: true,
      children: <Widget>[
        ListTile(
          title: const Text('Audio Samples Timestamp'),
          subtitle: Text(
            freyaExampleController.currentFreyaResult?.recorderSamples.timestamp
                    .toIso8601String() ??
                'null',
          ),
        ),
        ListTile(
          title: const Text('Audio Samples Length'),
          subtitle: Text(
            '${freyaExampleController.currentFreyaResult?.recorderSamples.length ?? 'null'}',
          ),
        ),
        ListTile(
          title: const Text('Audio Samples Duration'),
          subtitle: Text(
            '${freyaExampleController.currentFreyaResult?.recorderSamples.duration ?? 'null'}',
          ),
        ),
        const Divider(),
        ListTile(
          title: const Text('Should Process Analysis'),
          trailing: Switch(
            value: freyaExampleController.shouldProcessAnalysis,
            onChanged: (bool value) {
              freyaExampleController.setShouldProcessAnalysis(
                shouldProcessAnalysis: value,
              );
            },
          ),
        ),
        ListTile(
          title: const Text('Freya Result Timestamp'),
          subtitle: Text(
            freyaExampleController.currentFreyaResult?.timestamp
                    .toIso8601String() ??
                'null',
          ),
        ),
        ListTile(
          title: const Text('Freya Result Duration'),
          subtitle: Text(
            '${freyaExampleController.currentFreyaResult?.duration ?? 'null'}',
          ),
        ),
        ListTile(
          title: const Text('Pitch'),
          subtitle: Text(
            freyaExampleController.currentFreyaResult?.pitchResult.pitch
                    .toString() ??
                'null',
          ),
        ),
        ListTile(
          title: const Text('Pitch Confidence'),
          subtitle: Text(
            freyaExampleController.currentFreyaResult?.pitchResult.confidence
                    .toString() ??
                'null',
          ),
        ),
        ListTile(
          title: const Text('Chroma'),
          subtitle: Text(
            freyaExampleController
                    .currentFreyaResult
                    ?.chromaResult
                    .dominantPitchClassName ??
                'null',
          ),
        ),
      ],
    );
  }
}
