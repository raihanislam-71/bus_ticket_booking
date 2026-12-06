import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';

/// Dedicated Help & Support screen with Rai Bus customer care details.
class HelpSupportView extends StatelessWidget {
  const HelpSupportView({super.key});

  @override
  Widget build(BuildContext context) {
    final Color bgColor = AppTheme.scaffoldBg(context);
    final Color cardColor = AppTheme.cardBg(context);
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);
    final Color borderColor = AppTheme.borderColor(context);

    return Scaffold(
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('settings')
                  .doc('support')
                  .snapshots(),
              builder: (context, snapshot) {
                final data = snapshot.data?.data();
                final phone = (data?['hotline'] as String?)?.isNotEmpty == true
                    ? data!['hotline'] as String
                    : 'support_phone'.tr;
                final email = (data?['email'] as String?)?.isNotEmpty == true
                    ? data!['email'] as String
                    : 'support_email'.tr;
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'support_title'.tr,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'support_subtitle'.tr,
                        style: TextStyle(fontSize: 14, color: mutedColor),
                      ),
                      const SizedBox(height: 20),
                      _SupportRow(
                        icon: Icons.phone_outlined,
                        text: phone,
                        titleColor: titleColor,
                      ),
                      Divider(height: 24, color: borderColor),
                      _SupportRow(
                        icon: Icons.email_outlined,
                        text: email,
                        titleColor: titleColor,
                      ),
                      Divider(height: 24, color: borderColor),
                      _SupportRow(
                        icon: Icons.access_time_rounded,
                        text: 'support_hours'.tr,
                        titleColor: titleColor,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SupportRow extends StatelessWidget {
  const _SupportRow({
    required this.icon,
    required this.text,
    required this.titleColor,
  });

  final IconData icon;
  final String text;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.orange, size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: titleColor,
            ),
          ),
        ),
      ],
    );
  }
}
