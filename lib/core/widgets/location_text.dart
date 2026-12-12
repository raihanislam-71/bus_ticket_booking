import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_theme.dart';
import '../localization/app_translator.dart';
import '../services/location_translation_service.dart';

class LocationText extends StatelessWidget {
  const LocationText({
    super.key,
    required this.text,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<LocationTranslationResult>(
      future: LocationTranslationService.translate(text),
      builder: (context, snapshot) {
        final result = snapshot.data;
        final displayedText = result?.text ?? AppTranslator.location(text);
        final spans = <InlineSpan>[TextSpan(text: displayedText)];

        if (result?.translatedByGoogle ?? false) {
          spans.add(
            TextSpan(
              text: ' · Google Translate',
              style: TextStyle(
                fontSize: 8,
                color: AppTheme.mutedColor(context),
              ),
            ),
          );
        } else if ((result?.unavailable ?? false) || snapshot.hasError) {
          spans.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Tooltip(
                message: 'location_translation_unavailable'.tr,
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 12,
                  color: AppTheme.mutedColor(context),
                ),
              ),
            ),
          );
        }

        return Text.rich(
          TextSpan(children: spans),
          style: style,
          maxLines: maxLines,
          overflow: overflow,
          textAlign: textAlign,
        );
      },
    );
  }
}
