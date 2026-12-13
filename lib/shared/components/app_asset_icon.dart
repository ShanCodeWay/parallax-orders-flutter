import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppAssetIcon extends StatefulWidget {
  const AppAssetIcon({
    super.key,
    required this.path,
    this.size = 42,
    this.color,
  });

  final String path;
  final double size;
  final Color? color;

  @override
  State<AppAssetIcon> createState() => _AppAssetIconState();
}

class _AppAssetIconState extends State<AppAssetIcon> {
  static final RegExp _embeddedImageRegex =
      RegExp(r'data:image\/[a-zA-Z0-9+.-]+;base64,([^"\x27\s]+)');
  static final Map<String, _ParsedSvg> _cache = {};

  Future<_ParsedSvg>? _future;

  @override
  void initState() {
    super.initState();
    _initFuture();
  }

  @override
  void didUpdateWidget(covariant AppAssetIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _initFuture();
    }
  }

  void _initFuture() {
    if (widget.path.toLowerCase().endsWith('.svg') &&
        !_cache.containsKey(widget.path)) {
      _future = _loadSvg(widget.path);
    } else {
      _future = null;
    }
  }

  Future<_ParsedSvg> _loadSvg(String path) async {
    final raw = await DefaultAssetBundle.of(context).loadString(path);
    final match = _embeddedImageRegex.firstMatch(raw);
    final parsed = match != null
        ? _ParsedSvg(rasterBytes: base64Decode(match.group(1)!))
        : _ParsedSvg(vectorXml: raw);
    _cache[path] = parsed;
    return parsed;
  }

  Widget _buildParsed(_ParsedSvg parsed) {
    if (parsed.rasterBytes != null) {
      return Image.memory(
        parsed.rasterBytes!,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
        color: widget.color,
      );
    }

    return SvgPicture.string(
      parsed.vectorXml!,
      width: widget.size,
      height: widget.size,
      colorFilter: widget.color != null
          ? ColorFilter.mode(widget.color!, BlendMode.srcIn)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.path.toLowerCase().endsWith('.svg')) {
      return Image.asset(
        widget.path,
        width: widget.size,
        height: widget.size,
        color: widget.color,
      );
    }

    final cached = _cache[widget.path];
    if (cached != null) {
      return _buildParsed(cached);
    }

    return FutureBuilder<_ParsedSvg>(
      future: _future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SizedBox(width: widget.size, height: widget.size);
        }
        return _buildParsed(snapshot.data!);
      },
    );
  }
}

class _ParsedSvg {
  const _ParsedSvg({this.rasterBytes, this.vectorXml});

  final Uint8List? rasterBytes;
  final String? vectorXml;
}