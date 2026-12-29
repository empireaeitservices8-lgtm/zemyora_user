class ReferralMeModel {
  final String id;
  final String referralCode;
  final String shareLink;
  final String rewardBalanceInr;
  final String totalEarnedInr;
  final int totalReferrals;
  final int successfulReferrals;

  const ReferralMeModel({
    this.id = '',
    this.referralCode = '',
    this.shareLink = '',
    this.rewardBalanceInr = '0.00',
    this.totalEarnedInr = '0.00',
    this.totalReferrals = 0,
    this.successfulReferrals = 0,
  });

  String get formattedTotalEarned {
    final val = double.tryParse(totalEarnedInr) ?? 0;
    return val == val.roundToDouble()
        ? '₹${val.toInt()}'
        : '₹${val.toStringAsFixed(2)}';
  }

  String get displayLink {
    if (shareLink.isEmpty) return '-';
    return shareLink.replaceFirst(RegExp(r'^https?://'), '');
  }

  factory ReferralMeModel.fromJson(Map<String, dynamic> json) {
    return ReferralMeModel(
      id: (json['id'] ?? '').toString(),
      referralCode: (json['referral_code'] ?? '').toString(),
      shareLink: (json['share_link'] ?? '').toString(),
      rewardBalanceInr: (json['reward_balance_inr'] ?? '0.00').toString(),
      totalEarnedInr: (json['total_earned_inr'] ?? '0.00').toString(),
      totalReferrals: int.tryParse('${json['total_referrals'] ?? 0}') ?? 0,
      successfulReferrals:
          int.tryParse('${json['successful_referrals'] ?? 0}') ?? 0,
    );
  }
}

class ReferralItemModel {
  final String id;
  final String referredUserName;
  final String referralCodeUsed;
  final String status;
  final String rewardAmountInr;
  final String? qualifiedAt;
  final String? rewardedAt;
  final String? createdAt;

  const ReferralItemModel({
    required this.id,
    required this.referredUserName,
    this.referralCodeUsed = '',
    required this.status,
    this.rewardAmountInr = '0.00',
    this.qualifiedAt,
    this.rewardedAt,
    this.createdAt,
  });

  String get statusSubtitle {
    switch (status.trim().toUpperCase()) {
      case 'REWARDED':
        final amt = double.tryParse(rewardAmountInr) ?? 0;
        if (amt > 0) {
          final amtStr = amt == amt.roundToDouble()
              ? '₹${amt.toInt()}'
              : '₹${amt.toStringAsFixed(2)}';
          return 'Qualified · $amtStr credited';
        }
        return 'Qualified · reward credited';
      case 'QUALIFIED':
        return 'Qualified · reward processing';
      case 'REGISTERED':
      case 'PENDING':
        return 'Pending eligibility';
      default:
        final v = status.trim();
        if (v.isEmpty) return 'Pending eligibility';
        return '${v[0].toUpperCase()}${v.substring(1).toLowerCase()}';
    }
  }

  factory ReferralItemModel.fromJson(Map<String, dynamic> json) {
    return ReferralItemModel(
      id: (json['id'] ?? '').toString(),
      referredUserName:
          (json['referred_user_name'] ?? 'Referral').toString().trim(),
      referralCodeUsed: (json['referral_code_used'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      rewardAmountInr: (json['reward_amount_inr'] ?? '0.00').toString(),
      qualifiedAt: json['qualified_at']?.toString(),
      rewardedAt: json['rewarded_at']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}

class ReferralTransactionModel {
  final String id;
  final String txnType;
  final String amountInr;
  final String description;
  final String referenceId;
  final String? createdAt;

  const ReferralTransactionModel({
    required this.id,
    this.txnType = '',
    this.amountInr = '0.00',
    this.description = '',
    this.referenceId = '',
    this.createdAt,
  });

  factory ReferralTransactionModel.fromJson(Map<String, dynamic> json) {
    return ReferralTransactionModel(
      id: (json['id'] ?? '').toString(),
      txnType: (json['txn_type'] ?? '').toString(),
      amountInr: (json['amount_inr'] ?? '0.00').toString(),
      description: (json['description'] ?? '').toString(),
      referenceId: (json['reference_id'] ?? '').toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}

class ReferralTrackingModel {
  final List<ReferralItemModel> referrals;
  final List<ReferralTransactionModel> rewardTransactions;

  const ReferralTrackingModel({
    this.referrals = const [],
    this.rewardTransactions = const [],
  });

  factory ReferralTrackingModel.fromJson(Map<String, dynamic> json) {
    final refsRaw = json['referrals'];
    final txnsRaw = json['reward_transactions'];

    return ReferralTrackingModel(
      referrals: refsRaw is List
          ? refsRaw
              .whereType<Map>()
              .map(
                (e) => ReferralItemModel.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList()
          : const [],
      rewardTransactions: txnsRaw is List
          ? txnsRaw
              .whereType<Map>()
              .map(
                (e) => ReferralTransactionModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
          : const [],
    );
  }
}
