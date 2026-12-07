import 'package:flutter/material.dart';

import 'state_views.dart';

/// Loads data once and shows the right thing:
///   - spinner while loading
///   - error message + Retry button when it fails
///   - your own widget (builder) when the data arrived
///
/// Pull-to-refresh is built in: [builder] must return a scrollable widget
/// (ListView, CustomScrollView ...) with AlwaysScrollableScrollPhysics.
class LoadableView<T> extends StatefulWidget {
  final Future<T> Function() loader;
  final Widget Function(BuildContext context, T data) builder;

  const LoadableView({super.key, required this.loader, required this.builder});

  @override
  State<LoadableView<T>> createState() => _LoadableViewState<T>();
}

class _LoadableViewState<T> extends State<LoadableView<T>> {
  T? _data;
  bool _hasData = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final result = await widget.loader();
      if (!mounted) return; // the screen was closed while we waited
      setState(() {
        _data = result;
        _hasData = true;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      if (_hasData) {
        // A refresh failed: keep the old data, just tell the user.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(friendlyError(e))),
        );
      } else {
        setState(() => _error = e);
      }
    }
  }

  void _retry() {
    setState(() => _error = null); // back to the spinner
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasData) {
      return RefreshIndicator(
        onRefresh: _load,
        child: widget.builder(context, _data as T),
      );
    }
    if (_error != null) {
      return ErrorView(message: friendlyError(_error!), onRetry: _retry);
    }
    return const LoadingView();
  }
}
