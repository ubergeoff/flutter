import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/user_model.dart';
import '../../../shared/widgets/vitality_tier_badge.dart';
import '../../auth/bloc/auth_bloc.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        children: [
          _ProfileHeader(user: user),
          const SizedBox(height: 8),
          _ProfileSection(
            items: [
              _ProfileItem(
                icon: Icons.person_outline,
                label: 'Full Name',
                value: user.fullName,
              ),
              _ProfileItem(
                icon: Icons.badge_outlined,
                label: 'Member Number',
                value: user.memberNumber,
              ),
              _ProfileItem(
                icon: Icons.email_outlined,
                label: 'Email',
                value: user.email,
              ),
              _ProfileItem(
                icon: Icons.phone_outlined,
                label: 'Phone',
                value: user.phone,
              ),
              _ProfileItem(
                icon: Icons.credit_card_outlined,
                label: 'ID Number',
                value: '${user.idNumber.substring(0, 6)}*******',
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ProfileSection(
            title: 'Settings',
            items: [
              _ProfileItem(
                icon: Icons.notifications_outlined,
                label: 'Notifications',
                trailing: Switch(
                  value: true,
                  onChanged: (_) {},
                  activeColor: AppColors.primary,
                ),
              ),
              _ProfileItem(
                icon: Icons.fingerprint,
                label: 'Biometric Login',
                trailing: Switch(
                  value: true,
                  onChanged: (_) {},
                  activeColor: AppColors.primary,
                ),
              ),
              _ProfileItem(
                icon: Icons.lock_outline,
                label: 'Change PIN',
                trailing: const Icon(Icons.chevron_right,
                    color: AppColors.textSecondary),
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ProfileSection(
            title: 'Support',
            items: [
              _ProfileItem(
                icon: Icons.help_outline,
                label: 'Help & FAQ',
                trailing: const Icon(Icons.chevron_right,
                    color: AppColors.textSecondary),
                onTap: () {},
              ),
              _ProfileItem(
                icon: Icons.headset_mic_outlined,
                label: 'Contact Us',
                trailing: const Icon(Icons.chevron_right,
                    color: AppColors.textSecondary),
                onTap: () {},
              ),
              _ProfileItem(
                icon: Icons.privacy_tip_outlined,
                label: 'Privacy Policy',
                trailing: const Icon(Icons.chevron_right,
                    color: AppColors.textSecondary),
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: OutlinedButton.icon(
              onPressed: () => context
                  .read<AuthBloc>()
                  .add(const AuthLogoutRequested()),
              icon: const Icon(Icons.logout, color: AppColors.error),
              label: const Text(
                'Sign Out',
                style: TextStyle(color: AppColors.error),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.error),
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Center(
            child: Text(
              'Discovery Life v1.0.0',
              style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Text(
              user.firstName[0] + user.lastName[0],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user.fullName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          VitalityTierBadge(tier: user.vitalityTier, size: 13),
        ],
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({required this.items, this.title});

  final List<Widget> items;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Text(
              title!,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: AppColors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
          ),
        Container(
          color: Colors.white,
          child: Column(
            children: items
                .map(
                  (item) => Column(
                    children: [
                      item,
                      if (item != items.last)
                        const Divider(
                          height: 1,
                          indent: 56,
                          endIndent: 20,
                        ),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _ProfileItem extends StatelessWidget {
  const _ProfileItem({
    required this.icon,
    required this.label,
    this.value,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(label, style: const TextStyle(fontSize: 14)),
      subtitle: value != null
          ? Text(value!,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary))
          : null,
      trailing: trailing,
      onTap: onTap,
    );
  }
}
