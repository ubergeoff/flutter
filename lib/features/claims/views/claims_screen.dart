import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/claim_model.dart';
import '../../../data/models/policy_model.dart';
import '../bloc/claims_bloc.dart';

class ClaimsScreen extends StatefulWidget {
  const ClaimsScreen({
    super.key,
    required this.userId,
    required this.policies,
  });

  final String userId;
  final List<PolicyModel> policies;

  @override
  State<ClaimsScreen> createState() => _ClaimsScreenState();
}

class _ClaimsScreenState extends State<ClaimsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<ClaimsBloc>().add(ClaimsLoadRequested(widget.userId));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Claims'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'My Claims'),
            Tab(text: 'Submit Claim'),
          ],
        ),
      ),
      body: BlocConsumer<ClaimsBloc, ClaimsState>(
        listener: (context, state) {
          if (state is ClaimsSubmitted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    'Claim ${state.claim.claimNumber} submitted successfully!'),
                backgroundColor: AppColors.vitality,
              ),
            );
            _tabController.animateTo(0);
            context
                .read<ClaimsBloc>()
                .add(ClaimsLoadRequested(widget.userId));
          } else if (state is ClaimsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          return TabBarView(
            controller: _tabController,
            children: [
              _ClaimsListTab(state: state),
              _SubmitClaimTab(
                policies: widget.policies,
                isSubmitting: state is ClaimsSubmitting,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ClaimsListTab extends StatelessWidget {
  const _ClaimsListTab({required this.state});

  final ClaimsState state;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      ClaimsInitial() || ClaimsLoading() => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ClaimsLoaded(:final claims) when claims.isEmpty => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.assignment_outlined,
                  size: 64, color: AppColors.textSecondary),
              SizedBox(height: 16),
              Text('No claims found',
                  style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ClaimsLoaded(:final claims) => ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: claims.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, i) => _ClaimDetailCard(claim: claims[i]),
        ),
      ClaimsSubmitted(:final claim) => Center(
          child: _SuccessView(claim: claim),
        ),
      _ => const SizedBox.shrink(),
    };
  }
}

class _ClaimDetailCard extends StatelessWidget {
  const _ClaimDetailCard({required this.claim});

  final ClaimModel claim;

  Color get _statusColor => switch (claim.status) {
        ClaimStatusType.submitted => AppColors.accent,
        ClaimStatusType.underReview => AppColors.warning,
        ClaimStatusType.documentsRequired => AppColors.warning,
        ClaimStatusType.approved => AppColors.vitality,
        ClaimStatusType.declined => AppColors.error,
        ClaimStatusType.paid => AppColors.vitality,
      };

  IconData get _statusIcon => switch (claim.status) {
        ClaimStatusType.submitted => Icons.upload_outlined,
        ClaimStatusType.underReview => Icons.search_outlined,
        ClaimStatusType.documentsRequired => Icons.upload_file_outlined,
        ClaimStatusType.approved => Icons.check_circle_outlined,
        ClaimStatusType.declined => Icons.cancel_outlined,
        ClaimStatusType.paid => Icons.payments_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'en_ZA', symbol: 'R ', decimalDigits: 0);
    final dateFmt = DateFormat('d MMM yyyy');

    return Container(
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(claim.typeLabel,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(claim.claimNumber,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_statusIcon, color: _statusColor, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      claim.statusLabel,
                      style: TextStyle(
                        color: _statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              Expanded(
                child: _ClaimStat('Claim Amount', fmt.format(claim.claimAmount)),
              ),
              Expanded(
                child: _ClaimStat('Submitted', dateFmt.format(claim.submittedDate)),
              ),
            ],
          ),
          if (claim.notes != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      claim.notes!,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (claim.documents.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: claim.documents
                  .map((d) => Chip(
                        avatar: const Icon(Icons.attach_file, size: 14),
                        label: Text(d,
                            style: const TextStyle(fontSize: 11)),
                        padding: EdgeInsets.zero,
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _ClaimStat extends StatelessWidget {
  const _ClaimStat(this.label, this.value);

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
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      ],
    );
  }
}

class _SubmitClaimTab extends StatefulWidget {
  const _SubmitClaimTab({required this.policies, required this.isSubmitting});

  final List<PolicyModel> policies;
  final bool isSubmitting;

  @override
  State<_SubmitClaimTab> createState() => _SubmitClaimTabState();
}

class _SubmitClaimTabState extends State<_SubmitClaimTab> {
  PolicyModel? _selectedPolicy;
  ClaimType _selectedType = ClaimType.disability;
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPolicy == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a policy')),
      );
      return;
    }

    context.read<ClaimsBloc>().add(
          ClaimsSubmitRequested(
            policyId: _selectedPolicy!.id,
            policyNumber: _selectedPolicy!.policyNumber,
            type: _selectedType,
            claimAmount: double.parse(_amountController.text),
            notes: _notesController.text.isNotEmpty
                ? _notesController.text
                : null,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Submit a New Claim',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Fill in the details below and our team will assess your claim.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 24),
            const Text('Select Policy',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...widget.policies.map(
              (p) => RadioListTile<PolicyModel>(
                value: p,
                groupValue: _selectedPolicy,
                onChanged: (v) => setState(() => _selectedPolicy = v),
                title: Text(p.typeLabel,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(p.policyNumber),
                activeColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Claim Type',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            DropdownButtonFormField<ClaimType>(
              value: _selectedType,
              decoration: const InputDecoration(labelText: 'Claim Type'),
              items: ClaimType.values.map((t) {
                final label = switch (t) {
                  ClaimType.death => 'Death Claim',
                  ClaimType.disability => 'Disability Claim',
                  ClaimType.dreadDisease => 'Dread Disease Claim',
                  ClaimType.income => 'Income Protection Claim',
                  ClaimType.retrenchment => 'Retrenchment Claim',
                };
                return DropdownMenuItem(value: t, child: Text(label));
              }).toList(),
              onChanged: (v) => setState(() => _selectedType = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Claim Amount (R)',
                prefixIcon:
                    Icon(Icons.attach_money, color: AppColors.primary),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Please enter an amount';
                if (double.tryParse(v) == null) return 'Invalid amount';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Additional Notes (optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppColors.accent.withOpacity(0.2)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.accent, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'You may be required to upload supporting documents after submission.',
                      style:
                          TextStyle(color: AppColors.accent, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: widget.isSubmitting ? null : _submit,
              child: widget.isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('Submit Claim'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.claim});

  final ClaimModel claim;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: AppColors.vitality,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, color: Colors.white, size: 40),
        ),
        const SizedBox(height: 20),
        const Text(
          'Claim Submitted',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          claim.claimNumber,
          style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 16),
        ),
        const SizedBox(height: 4),
        const Text(
          'Our team will review your claim within 3–5 business days.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
