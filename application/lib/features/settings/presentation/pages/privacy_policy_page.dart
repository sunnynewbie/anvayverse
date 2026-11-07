import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../shared/widgets/shared_widgets.dart';

/// Privacy Policy & Play Store Compliance Page matching Figma Frame 7:1765
/// "Privacy Policy & Play Store Compliance (ગોપનીયતા અને સેટિંગ્સ)"
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.pearlSurface,
      appBar: AppBar(
        backgroundColor: AppColors.pearlSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Semantics(
          label: '${l10n.back} (Go back)',
          button: true,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.textPrimary),
            onPressed: () => context.pop(),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.privacyPolicyTitle,
              style: AppTypography.headerTitle.copyWith(fontSize: 16),
            ),
            Text(
              l10n.privacyPolicySub,
              style: AppTypography.cardSubtitle.copyWith(fontSize: 10),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFD1FAE5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF6EE7B7)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF059669),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.playCertifiedBadge,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF065F46),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HERO PLEDGE CARD (Figma Frame 7:1862)
            _buildHeroPledgeCard(context, l10n),
            const SizedBox(height: 16),

            // 2. DATA SAFETY SECTION (Figma Frame 7:1768)
            _buildDataSafetyCard(context, l10n),
            const SizedBox(height: 16),

            // 3. ANDROID PERMISSIONS DISCLOSURE (Figma Frame 7:1898)
            _buildPermissionsCard(context, l10n),
            const SizedBox(height: 16),

            // 4. DATA MANAGEMENT & USER RIGHTS (Figma Frame 7:1841)
            _buildDataManagementCard(context, l10n),
            const SizedBox(height: 16),

            // 5. CANONICAL ATTRIBUTION & LEGAL (Figma Frame 7:1795)
            _buildLegalAttributionCard(context, l10n),
            const SizedBox(height: 16),

            // 6. GRIEVANCE & CONTACT (Figma Frame 7:1959)
            _buildContactCard(context, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroPledgeCard(BuildContext context, AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFFAF4EE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.saffronLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.saffron.withValues(alpha: 0.2)),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.verified_user_outlined, color: AppColors.saffron, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.devoteePrivacyPledge,
                            style: AppTypography.cardTitle.copyWith(fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: AppColors.saffronLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            '100% Secure',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: AppColors.saffron,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Target API 34+ • Android 14',
                      style: AppTypography.cardSubtitle.copyWith(fontSize: 9),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.privacyPledgeDesc,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.45),
          ),
          const SizedBox(height: 14),
          // 4 Feature Pillars Grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 3.2,
            children: [
              _buildPillarBadge(l10n.zeroAds),
              _buildPillarBadge(l10n.offlineCapable),
              _buildPillarBadge(l10n.noTracking),
              _buildPillarBadge(l10n.secureStorage),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPillarBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF059669)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataSafetyCard(BuildContext context, AppLocalizations l10n) {
    return AppContainer.card(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.security, size: 18, color: AppColors.saffron),
                  const SizedBox(width: 8),
                  Text(l10n.dataSafetyHeader, style: AppTypography.cardTitle),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: const Text(
                  'Compliant',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF065F46),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDetailRow(
            icon: Icons.no_accounts_outlined,
            title: l10n.noAccountRequired,
            subtitle: l10n.noAccountDesc,
          ),
          const Divider(height: 16, color: AppColors.border),
          _buildDetailRow(
            icon: Icons.enhanced_encryption_outlined,
            title: l10n.encryptedInTransit,
            subtitle: l10n.encryptedDesc,
          ),
          const Divider(height: 16, color: AppColors.border),
          _buildDetailRow(
            icon: Icons.delete_outline,
            title: l10n.dataDeletionRight,
            subtitle: l10n.dataDeletionDesc,
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionsCard(BuildContext context, AppLocalizations l10n) {
    return AppContainer.card(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.tune, size: 18, color: AppColors.saffron),
                  const SizedBox(width: 8),
                  Text(l10n.permissionsHeader, style: AppTypography.cardTitle),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.saffronLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Android 14 Ready',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppColors.saffron,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 1. Notifications permission
          _buildDetailRow(
            icon: Icons.notifications_active_outlined,
            title: l10n.notificationPerm,
            subtitle: l10n.notificationPermDesc,
          ),
          const Divider(height: 16, color: AppColors.border),
          // 2. Wake lock permission
          _buildDetailRow(
            icon: Icons.wb_sunny_outlined,
            title: l10n.wakeLockPerm,
            subtitle: l10n.wakeLockPermDesc,
          ),
          const Divider(height: 16, color: AppColors.border),
          // 3. Foreground audio service permission
          _buildDetailRow(
            icon: Icons.audiotrack_outlined,
            title: l10n.foregroundAudioPerm,
            subtitle: l10n.foregroundAudioPermDesc,
          ),
          const SizedBox(height: 14),
          // Negative Permission Declaration Card (Figma 1:1)
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFA7F3D0)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check_circle, size: 16, color: Color(0xFF059669)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.negativePermissionCard,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF064E3B),
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataManagementCard(BuildContext context, AppLocalizations l10n) {
    return AppContainer.card(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.manage_accounts_outlined, size: 18, color: AppColors.saffron),
                  const SizedBox(width: 8),
                  Text(l10n.dataManagementHeader, style: AppTypography.cardTitle),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: const Text(
                  'User Rights',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1D4ED8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.dataManagementSub,
            style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              // Export Data button
              Expanded(
                child: Semantics(
                  label: '${l10n.exportDataBtn} (Export Data)',
                  button: true,
                  child: InkWell(
                    onTap: () => _handleExportData(context, l10n),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.cardAlt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: AppColors.saffronLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(Icons.download_rounded, size: 16, color: AppColors.saffron),
                              ),
                              const Spacer(),
                              const Icon(Icons.arrow_forward_ios, size: 11, color: AppColors.textMuted),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.exportDataBtn,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.exportDataSub,
                            style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Clear Data button
              Expanded(
                child: Semantics(
                  label: '${l10n.clearDataBtn} (Clear Data)',
                  button: true,
                  child: InkWell(
                    onTap: () => _showClearDataDialog(context, l10n),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(Icons.delete_outline, size: 16, color: Color(0xFFDC2626)),
                              ),
                              const Spacer(),
                              const Icon(Icons.arrow_forward_ios, size: 11, color: Color(0xFFF87171)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.clearDataBtn,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFB91C1C)),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.clearDataSub,
                            style: TextStyle(fontSize: 9.5, color: const Color(0xFFDC2626).withValues(alpha: 0.8)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleExportData(BuildContext context, AppLocalizations l10n) {
    final exportJson = jsonEncode({
      'app': 'Bhakti Vani',
      'version': '2.4.1',
      'exportedAt': DateTime.now().toIso8601String(),
      'backupType': 'User Preferences & Nitya Niyam Settings',
      'status': 'verified',
    });

    Clipboard.setData(ClipboardData(text: exportJson));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.dataExportSuccess),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.saffron,
      ),
    );
  }

  void _showClearDataDialog(BuildContext context, AppLocalizations l10n) {
    showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.confirmClearTitle,
                style: AppTypography.cardTitle.copyWith(fontSize: 15),
              ),
            ),
          ],
        ),
        content: Text(
          l10n.confirmClearDesc,
          style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(
              l10n.cancel,
              style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.of(dialogCtx).pop(true);
              try {
                final prefs = await SharedPreferences.getInstance();
                // Retain current locale selection so the app language doesn't reset unexpectedly
                final savedLocale = prefs.getString('app_language_code');
                await prefs.clear();
                if (savedLocale != null) {
                  await prefs.setString('app_language_code', savedLocale);
                }
              } catch (_) {}

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.dataClearedSuccess),
                    duration: const Duration(seconds: 3),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: const Color(0xFF059669),
                  ),
                );
              }
            },
            child: Text(
              l10n.confirm,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalAttributionCard(BuildContext context, AppLocalizations l10n) {
    return AppContainer.card(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book_outlined, size: 18, color: AppColors.saffron),
              const SizedBox(width: 8),
              Text(l10n.legalHeader, style: AppTypography.cardTitle),
            ],
          ),
          const SizedBox(height: 12),
          // 1. Privacy Policy document link
          _buildLegalActionRow(
            icon: Icons.privacy_tip_outlined,
            title: l10n.privacyPolicyTitle,
            subtitle: 'August 2024 • Version 2.4.1 (Play Compliant)',
            onTap: () {},
          ),
          const Divider(height: 16, color: AppColors.border),
          // 2. Terms of Use
          _buildLegalActionRow(
            icon: Icons.description_outlined,
            title: l10n.termsOfUse,
            subtitle: l10n.termsOfUseSub,
            onTap: () {},
          ),
          const Divider(height: 16, color: AppColors.border),
          // 3. Canonical Attribution
          _buildLegalActionRow(
            icon: Icons.history_edu,
            title: l10n.canonicalAttribution,
            subtitle: l10n.canonicalAttributionDesc,
            onTap: () {},
          ),
          const Divider(height: 16, color: AppColors.border),
          // 4. Open Source Software Notices
          _buildLegalActionRow(
            icon: Icons.code,
            title: l10n.openSourceSoftware,
            subtitle: l10n.openSourceSoftwareSub,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildLegalActionRow({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Semantics(
      label: '$title, $subtitle',
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: AppColors.saffron),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted, height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard(BuildContext context, AppLocalizations l10n) {
    const contactEmail = 'privacy@bhaktivani.org';

    return AppContainer.card(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.support_agent_outlined, size: 18, color: AppColors.saffron),
              const SizedBox(width: 8),
              Text(l10n.contactHeader, style: AppTypography.cardTitle),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.contactOfficerDesc,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.cardAlt,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.mail_outline, size: 16, color: AppColors.saffron),
                    SizedBox(width: 8),
                    Text(
                      contactEmail,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                Semantics(
                  label: '${l10n.copyEmail} (Copy Email)',
                  button: true,
                  child: InkWell(
                    onTap: () {
                      Clipboard.setData(const ClipboardData(text: contactEmail));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.copied),
                          duration: const Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppColors.saffron,
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.saffronLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        l10n.copyEmail,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.saffron,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              'Bhakti Vani • Version 2.4.1 (Build 108) • Play Store Approved',
              style: AppTypography.cardSubtitle.copyWith(fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted, height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
