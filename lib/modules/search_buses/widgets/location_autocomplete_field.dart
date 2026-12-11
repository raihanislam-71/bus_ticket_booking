import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_theme.dart';
import '../models/location_suggestion.dart';

class LocationAutocompleteField extends StatefulWidget {
  const LocationAutocompleteField({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    required this.onSelected,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<LocationSuggestion> onSelected;

  @override
  State<LocationAutocompleteField> createState() =>
      _LocationAutocompleteFieldState();
}

class _LocationAutocompleteFieldState extends State<LocationAutocompleteField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<LocationSuggestion>(
      textEditingController: widget.controller,
      focusNode: _focusNode,
      displayStringForOption: (suggestion) => suggestion.value,
      optionsBuilder: (value) {
        return LocationSuggestion.search(value.text);
      },
      onSelected: widget.onSelected,
      fieldViewBuilder:
          (context, textController, focusNode, onFieldSubmitted) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: AppTheme.iconColor(context),
                  size: 22,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.mutedColor(context),
                        ),
                      ),
                      TextField(
                        controller: textController,
                        focusNode: focusNode,
                        onChanged: widget.onChanged,
                        onSubmitted: (_) => onFieldSubmitted(),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.titleColor(context),
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'select_city'.tr,
                          hintStyle: TextStyle(
                            color: AppTheme.mutedColor(context),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 42),
              ],
            ),
          ),
      optionsViewBuilder: (context, selectSuggestion, options) {
        final suggestions = options.toList(growable: false);
        return Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 40, right: 48),
            child: Material(
              color: AppTheme.cardBg(context),
              elevation: 8,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: AppTheme.borderColor(context)),
                borderRadius: BorderRadius.circular(14),
              ),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: suggestions.length,
                  itemBuilder: (context, index) {
                    final suggestion = suggestions[index];
                    return ListTile(
                      dense: true,
                      title: Text(
                        suggestion.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppTheme.titleColor(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: suggestion.parentPath.isEmpty
                          ? null
                          : Text(
                              suggestion.parentPath,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppTheme.mutedColor(context),
                              ),
                            ),
                      onTap: () => selectSuggestion(suggestion),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
