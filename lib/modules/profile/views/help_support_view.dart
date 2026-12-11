import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../controllers/help_support_controller.dart';
import '../models/counter_support_model.dart';
import '../widgets/counter_support_card.dart';

/// Help & Support screen displaying active counter supports with auto-search.
class HelpSupportView extends StatelessWidget {
  const HelpSupportView({super.key});

  @override
  Widget build(BuildContext context) {
    final Color bgColor = AppTheme.scaffoldBg(context);
    final Color titleColor = AppTheme.titleColor(context);

    return GetBuilder<HelpSupportController>(
      builder: (controller) => Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          surfaceTintColor: bgColor,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            onPressed: Get.back<void>,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: titleColor,
              size: 20,
            ),
          ),
          title: Text(
            'help_support'.tr,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: titleColor,
            ),
          ),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: _buildSearchBar(context, controller),
                ),
                if (controller.suggestions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                    child: _buildSuggestionsBox(context, controller),
                  ),
                const SizedBox(height: 12),
                Expanded(child: _buildCounterList(context, controller)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(
    BuildContext context,
    HelpSupportController controller,
  ) {
    final Color cardColor = AppTheme.cardBg(context);
    final Color borderColor = AppTheme.borderColor(context);
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);

    return TextField(
      controller: controller.searchController,
      onChanged: controller.onSearchChanged,
      style: TextStyle(color: titleColor, fontSize: 15),
      decoration: InputDecoration(
        hintText: 'Search counter name...',
        hintStyle: TextStyle(color: mutedColor, fontSize: 14),
        prefixIcon: Icon(Icons.search_rounded, color: mutedColor),
        suffixIcon: controller.searchQuery.isNotEmpty
            ? IconButton(
                onPressed: controller.clearSearch,
                icon: Icon(Icons.close_rounded, color: mutedColor, size: 20),
              )
            : null,
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.orange, width: 1.4),
        ),
      ),
    );
  }

  Widget _buildSuggestionsBox(
    BuildContext context,
    HelpSupportController controller,
  ) {
    final Color cardColor = AppTheme.cardBg(context);
    final Color borderColor = AppTheme.borderColor(context);
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);

    return Container(
      constraints: const BoxConstraints(maxHeight: 220),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepNavy.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: controller.suggestions.length,
        separatorBuilder: (_, _) => Divider(height: 1, color: borderColor),
        itemBuilder: (context, index) {
          final CounterSupportModel item = controller.suggestions[index];
          return ListTile(
            dense: true,
            leading: const Icon(
              Icons.storefront_outlined,
              color: AppColors.orange,
              size: 18,
            ),
            title: Text(
              item.counterName,
              style: TextStyle(
                color: titleColor,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            subtitle: item.supportName.isNotEmpty
                ? Text(
                    item.supportName,
                    style: TextStyle(color: mutedColor, fontSize: 12),
                  )
                : null,
            onTap: () => controller.selectSuggestion(item),
          );
        },
      ),
    );
  }

  Widget _buildCounterList(
    BuildContext context,
    HelpSupportController controller,
  ) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final items = controller.filteredCounters;
    if (items.isEmpty) {
      return Center(
        child: Text(
          'No active counters found.',
          style: TextStyle(fontSize: 15, color: AppTheme.mutedColor(context)),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      itemCount: items.length,
      itemBuilder: (_, index) => CounterSupportCard(counter: items[index]),
    );
  }
}
