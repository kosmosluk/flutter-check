// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// @docImport 'package:flutter/cupertino.dart';
/// @docImport 'package:flutter/material.dart';
library;

import 'package:flutter/widgets.dart';

/// A minimal [WidgetsApp] wrapper for use in widget tests.
///
/// This provides a convenient way to wrap test widgets with the necessary
/// app-level widgets (like [Directionality], [MediaQuery], etc.) that
/// [WidgetsApp] provides, without the overhead of [MaterialApp] or [CupertinoApp].
///
/// Example usage:
/// ```dart
/// testWidgets('my test', (WidgetTester tester) async {
///   await tester.pumpWidget(
///     TestWidgetsApp(
///       home: GestureDetector(
///         onTap: () {},
///         child: Container(),
///       ),
///     ),
///   );
/// });
/// ```
///
/// For tests that require [Overlay] entries, use the [overlayEntries] parameter:
/// ```dart
/// testWidgets('overlay test', (WidgetTester tester) async {
///   await tester.pumpWidget(
///     TestWidgetsApp(
///       home: const SizedBox(),
///       overlayEntries: [(context) => const Text('Overlay Content')],
///     ),
///   );
/// });
/// ```
// TODO(rkishan516): Move this to flutter_test package.
// Tracking issue: https://github.com/flutter/flutter/issues/181283
class TestWidgetsApp extends StatefulWidget {
  /// Creates a minimal [WidgetsApp] for testing.
  const TestWidgetsApp({
    super.key,
    required this.home,
    this.color = const Color(0xFFFFFFFF),
    this.overlayEntries,
  });

  /// The widget to display within the app.
  final Widget home;

  /// The primary color for the application.
  ///
  /// Defaults to white.
  final Color color;

  /// Optional list of widget builders for overlay entries.
  ///
  /// When provided, the [home] widget will be wrapped in an [Overlay] with
  /// these entries stacked on top. The entries are automatically created
  /// and disposed when the widget is removed from the tree.
  final List<WidgetBuilder>? overlayEntries;

  @override
  State<TestWidgetsApp> createState() => _TestWidgetsAppState();
}

class _TestWidgetsAppState extends State<TestWidgetsApp> {
  List<OverlayEntry>? _overlayEntries;

  @override
  void initState() {
    super.initState();
    _createOverlayEntries();
  }

  void _createOverlayEntries() {
    if (widget.overlayEntries == null) {
      return;
    }
    _overlayEntries = <OverlayEntry>[
      OverlayEntry(builder: (BuildContext context) => widget.home),
      for (final WidgetBuilder builder in widget.overlayEntries!) OverlayEntry(builder: builder),
    ];
  }

  @override
  void dispose() {
    if (_overlayEntries != null) {
      for (final OverlayEntry entry in _overlayEntries!) {
        entry.remove();
        entry.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: widget.color,
      home: _overlayEntries != null ? Overlay(initialEntries: _overlayEntries!) : widget.home,
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
        return PageRouteBuilder<T>(
          pageBuilder:
              (
                BuildContext context,
                Animation<double> animation,
                Animation<double> secondaryAnimation,
              ) => builder(context),
        );
      },
    );
  }
}
