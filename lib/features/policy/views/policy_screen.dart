import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/policy_model.dart';
import '../bloc/policy_bloc.dart';

class PolicyScreen extends StatefulWidget {
  const PolicyScreen({super.key, required this.userId});

  final String userId;

  @override
  State<PolicyScreen> createState() => _PolicyScreenState();
}

class _PolicyScreenState extends State<PolicyScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PolicyBloc>().add(PolicyLoadRequested(widget.userId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Policies'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: BlocBuilder<PolicyBloc, PolicyState>(
        builder: (context, state) => switch (state) {
          PolicyInitial() || PolicyLoading() => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          PolicyLoaded(:final policies) => _PolicyList(policies: policies),
          PolicyDetailLoaded(:final policy) =>
            _PolicyDetailView(policy: policy),
          PolicyError(:final message) => Center(child: Text(message)),
        },
      ),
    );
  }
}

class _PolicyList extends StatelessWidget {
  const _PolicyList({required this.policies});

  final List<PolicyModel> policies;

  @override
  Widget build(BuildContext context) {
    final activePolicies =
        policies.where((p) => p.status == PolicyStatus.active).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _CoverSummaryCard(policies: activePolicies),
        const SizedBox(height: 24),
        ...policies.map(
          (p) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _PolicyDetailCard(
              policy: p,
              onTap: () => context
                  .read<PolicyBloc>()
                  .add(PolicyDetailRequested(p.id)),
            ),
          ),
        ),
      ],
    );
  }
}

class _CoverSummaryCard extends StatelessWidget {
  const _CoverSummaryCard({required this.policies});

  final List<PolicyModel> policies;

  @override
  Widget build(BuildContext context) {
    final totalCover = policies.fold(0.0, (sum, p) => sum + p.coverAmount);
    final totalPremium =
        policies.fold(0.0, (sum, p) => sum + p.monthlyPremium);
    final fmt = NumberFormat.currency(locale: 'en_ZA', symbol: 'R ', decimalDigits: 0);
    final fmtSmall = NumberFormat.currency(locale: 'en_ZA', symbol: 'R ', decimalDigits: 2);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Cover',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            fmt.format(totalCover),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _CoverStat(
                  label: 'Monthly Premium',
                  value: fmtSmall.format(totalPremium),
                ),
              ),
              Expanded(
                child: _CoverStat(
                  label: 'Active Policies',
                  value: '${policies.length}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CoverStat extends StatelessWidget {
  const _CoverStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PolicyDetailCard extends StatelessWidget {
  const _PolicyDetailCard({required this.policy, required this.onTap});

  final PolicyModel policy;
  final VoidCallback onTap;

  IconData get _icon => switch (policy.type) {
        PolicyType.life => Icons.favorite,
        PolicyType.disability => Icons.accessible,
        PolicyType.dread => Icons.medical_services,
        PolicyType.income => Icons.account_balance_wallet,
      };

  Color get _iconColor => switch (policy.type) {
        PolicyType.life => AppColors.error,
        PolicyType.disability => AppColors.accent,
        PolicyType.dread => AppColors.warning,
        PolicyType.income => AppColors.vitality,
      };

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'en_ZA', symbol: 'R ', decimalDigits: 0);
    final fmtSmall = NumberFormat.currency(locale: 'en_ZA', symbol: 'R ', decimalDigits: 2);
    final dateFmt = DateFormat('d MMM yyyy');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_icon, color: _iconColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        policy.typeLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        policy.policyNumber,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.textSecondary),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: _PolicyStat(
                    label: 'Cover Amount',
                    value: fmt.format(policy.coverAmount),
                  ),
                ),
                Expanded(
                  child: _PolicyStat(
                    label: 'Monthly Premium',
                    value: fmtSmall.format(policy.monthlyPremium),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _PolicyStat(
                    label: 'Inception Date',
                    value: dateFmt.format(policy.inceptionDate),
                  ),
                ),
                Expanded(
                  child: _PolicyStat(
                    label: 'Next Premium',
                    value: dateFmt.format(policy.nextPremiumDate),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PolicyStat extends StatelessWidget {
  const _PolicyStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _PolicyDetailView extends StatelessWidget {
  const _PolicyDetailView({required this.policy});

  final PolicyModel policy;

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'en_ZA', symbol: 'R ', decimalDigits: 0);
    final fmtSmall = NumberFormat.currency(locale: 'en_ZA', symbol: 'R ', decimalDigits: 2);
    final dateFmt = DateFormat('d MMMM yyyy');

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(policy.typeLabel,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(policy.policyNumber,
            style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 20),
        _DetailSection(title: 'Cover Details', children: [
          _DetailRow('Cover Amount', fmt.format(policy.coverAmount)),
          _DetailRow('Monthly Premium', fmtSmall.format(policy.monthlyPremium)),
          _DetailRow('Inception Date', dateFmt.format(policy.inceptionDate)),
          _DetailRow('Next Premium Due', dateFmt.format(policy.nextPremiumDate)),
          _DetailRow('Status', policy.statusLabel),
        ]),
        if (policy.beneficiaries.isNotEmpty) ...[
          const SizedBox(height: 20),
          _DetailSection(
            title: 'Beneficiaries',
            children: policy.beneficiaries
                .map((b) => _BeneficiaryRow(beneficiary: b))
                .toList(),
          ),
        ],
        if (policy.description != null) ...[
          const SizedBox(height: 20),
          _DetailSection(title: 'About this Policy', children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(policy.description!,
                  style: const TextStyle(
                      color: AppColors.textSecondary, height: 1.5)),
            ),
          ]),
        ],
      ],
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: AppColors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14)),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 14)),
        ],
      ),
    );
  }
}

class _BeneficiaryRow extends StatelessWidget {
  const _BeneficiaryRow({required this.beneficiary});

  final BeneficiaryModel beneficiary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: Text(
              beneficiary.name[0],
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(beneficiary.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(beneficiary.relationship,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Text(
            '${beneficiary.allocation.toInt()}%',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
