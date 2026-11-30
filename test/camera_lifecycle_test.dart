import 'dart:async';

// The native camera cannot run in a widget test; keep the real controller/UI.
// ignore: depend_on_referenced_packages
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manticora/features/scan/scan_screen.dart';

class _Camera extends CameraPlatform {
  int nextId = 0;
  final active = <int>{};
  Completer<void>? opening;
  late final frames = StreamController<CameraImageData>.broadcast();
  late final errors = StreamController<CameraErrorEvent>.broadcast();
  @override
  Future<List<CameraDescription>> availableCameras() async => const [
    CameraDescription(
      name: 'rear',
      lensDirection: CameraLensDirection.back,
      sensorOrientation: 90,
    ),
  ];
  @override
  Future<int> createCamera(
    CameraDescription cameraDescription,
    ResolutionPreset? resolutionPreset, {
    bool enableAudio = false,
  }) async {
    active.add(++nextId);
    return nextId;
  }

  @override
  Future<void> initializeCamera(
    int cameraId, {
    ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown,
  }) async {
    await opening?.future;
  }

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int id) => Stream.value(
    CameraInitializedEvent(
      id,
      640,
      480,
      ExposureMode.auto,
      true,
      FocusMode.auto,
      true,
    ),
  );
  @override
  Stream<CameraErrorEvent> onCameraError(int id) => errors.stream;
  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() =>
      const Stream.empty();
  @override
  Future<void> setFlashMode(int id, FlashMode mode) async {}
  @override
  bool supportsImageStreaming() => true;
  @override
  Stream<CameraImageData> onStreamedFrameAvailable(
    int id, {
    CameraImageStreamOptions? options,
  }) => frames.stream;
  @override
  Future<void> dispose(int id) async {
    active.remove(id);
  }

  @override
  Widget buildPreview(int id) => Text('Vista cámara $id');
}

void main() {
  late _Camera camera;
  late CameraPlatform previous;
  setUp(() {
    previous = CameraPlatform.instance;
    camera = _Camera();
    CameraPlatform.instance = camera;
  });
  tearDown(() {
    CameraPlatform.instance = previous;
  });

  Future<void> pump(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2)),
      );
    }
  }

  testWidgets('camera preview returns after backgrounding the app', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ScanScreen()));
    await pump(tester);
    expect(find.text('Vista cámara 1'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await pump(tester);
    expect(camera.active, isEmpty);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pump(tester);
    expect(find.text('Vista cámara 2'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await pump(tester);
    expect(camera.active, isEmpty);
  });

  testWidgets('a camera opening during pause is released before resuming', (
    tester,
  ) async {
    camera.opening = Completer<void>();
    await tester.pumpWidget(const MaterialApp(home: ScanScreen()));
    await pump(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    camera.opening!.complete();
    await pump(tester);
    expect(camera.active, isEmpty);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pump(tester);
    expect(find.text('Vista cámara 2'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await pump(tester);
  });
}
