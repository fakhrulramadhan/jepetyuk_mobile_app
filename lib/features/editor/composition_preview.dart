import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'composition_service.dart';

class CompositionPreview extends StatelessWidget {
  const CompositionPreview({
    required this.composition,
    this.framed = true,
    super.key,
  });

  final PhotoComposition composition;

  /// When false the caller already provides the surrounding card.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final bytes = Uint8List.fromList(composition.bytes);
    return Semantics(
      label: 'Pratinjau hasil ${composition.photoCount} foto',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final ratio = composition.width / composition.height;
          var width = constraints.maxWidth;
          var height = width / ratio;
          if (height > constraints.maxHeight) {
            height = constraints.maxHeight;
            width = height * ratio;
          }
          final image = DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: JepretYukShadows.lifted,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.memory(bytes, fit: BoxFit.contain),
            ),
          );
          return Center(
            child: SizedBox(
              width: width,
              height: height,
              child: framed
                  ? Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: JepretYukColors.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: JepretYukColors.border),
                      ),
                      child: image,
                    )
                  : image,
            ),
          );
        },
      ),
    );
  }
}
