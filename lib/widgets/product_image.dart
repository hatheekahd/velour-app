import 'package:flutter/material.dart';
import '../models/product.dart';

/// High-quality product image widget.
/// Tries the network URL first (crisp, high-res).
/// Falls back to local asset if network is unavailable.
class ProductImage extends StatefulWidget {
  final Product product;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const ProductImage({
    super.key,
    required this.product,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  State<ProductImage> createState() => _ProductImageState();
}

class _ProductImageState extends State<ProductImage> {
  bool _networkFailed = false;

  @override
  Widget build(BuildContext context) {
    Widget img;

    if (!_networkFailed) {
      img = Image.network(
        widget.product.imageAsset,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        filterQuality: FilterQuality.high,
        cacheWidth: 800,
        errorBuilder: (_, __, ___) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _networkFailed = true);
          });
          return _assetImage();
        },
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return Stack(
            children: [
              _assetImage(), // show local while loading
              child,
            ],
          );
        },
      );
    } else {
      img = _assetImage();
    }

    if (widget.borderRadius != null) {
      return ClipRRect(borderRadius: widget.borderRadius!, child: img);
    }
    return img;
  }

  Widget _assetImage() => Image.asset(
        widget.product.imageAsset,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, __, ___) => Container(
          width: widget.width,
          height: widget.height,
          color: const Color(0xFFF5F5F5),
          child: const Icon(Icons.image, color: Color(0xFF9E9E9E), size: 40),
        ),
      );
}
