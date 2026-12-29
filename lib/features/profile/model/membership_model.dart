import 'package:intl/intl.dart';

class MembershipPlanModel {
  final int id;
  final String code;
  final String name;
  final String description;
  final String billingInterval;
  final String priceInr;
  final String currency;
  final String displayPrice;
  final String formattedPrice;
  final int consultationDiscountPercent;
  final bool includesLiveYoga;
  final bool includesYogaLibrary;
  final bool includesWellnessProgrammes;
  final int tierRank;
  final List<String> features;
  final String appleProductId;
  final String googleProductId;

  const MembershipPlanModel({
    required this.id,
    this.code = '',
    required this.name,
    this.description = '',
    this.billingInterval = 'MONTHLY',
    this.priceInr = '0.00',
    this.currency = 'INR',
    this.displayPrice = '0.00',
    required this.formattedPrice,
    this.consultationDiscountPercent = 0,
    this.includesLiveYoga = false,
    this.includesYogaLibrary = true,
    this.includesWellnessProgrammes = false,
    this.tierRank = 1,
    this.features = const [],
    this.appleProductId = '',
    this.googleProductId = '',
  });

  bool get isYearly => billingInterval.toUpperCase().contains('YEAR');

  String get intervalUnit => isYearly ? 'year' : 'month';

  String get priceWithInterval => '$formattedPrice / $intervalUnit';

  String get accessPeriodLabel =>
      isYearly ? 'One year of access' : 'One month of access';

  String get accessLabel => includesYogaLibrary
      ? 'Access to eligible recorded classes'
      : (features.isNotEmpty
          ? features.first
          : 'Access to eligible wellness content');

  factory MembershipPlanModel.fromJson(Map<String, dynamic> json) {
    final idRaw = json['id'];
    final idInt = idRaw is int ? idRaw : int.tryParse('$idRaw') ?? 0;
    final featuresRaw = json['features'];
    final parsedFeatures = featuresRaw is List
        ? featuresRaw.map((e) => e.toString()).where((s) => s.isNotEmpty).toList()
        : const <String>[];
    final priceStr = (json['formatted_price'] ??
            '₹${(json['display_price'] ?? json['price_inr'] ?? '0').toString().replaceAll('.00', '')}')
        .toString();

    return MembershipPlanModel(
      id: idInt,
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? 'Membership').toString(),
      description: (json['description'] ?? '').toString(),
      billingInterval: (json['billing_interval'] ?? 'MONTHLY').toString(),
      priceInr: (json['price_inr'] ?? '0.00').toString(),
      currency: (json['currency'] ?? 'INR').toString(),
      displayPrice: (json['display_price'] ?? '0.00').toString(),
      formattedPrice: priceStr,
      consultationDiscountPercent:
          int.tryParse('${json['consultation_discount_percent'] ?? 0}') ?? 0,
      includesLiveYoga: json['includes_live_yoga'] == true,
      includesYogaLibrary: json['includes_yoga_library'] != false,
      includesWellnessProgrammes: json['includes_wellness_programmes'] == true,
      tierRank: int.tryParse('${json['tier_rank'] ?? 1}') ?? 1,
      features: parsedFeatures,
      appleProductId: (json['apple_product_id'] ?? '').toString(),
      googleProductId: (json['google_product_id'] ?? '').toString(),
    );
  }
}

class MembershipSubscriptionModel {
  final int id;
  final MembershipPlanModel? plan;
  final String status;
  final bool isCurrentlyActive;
  final String startedAt;
  final String currentPeriodEnd;
  final bool autoRenew;
  final String? cancelledAt;
  final String gateway;
  final String createdAt;

  const MembershipSubscriptionModel({
    required this.id,
    this.plan,
    this.status = 'ACTIVE',
    this.isCurrentlyActive = true,
    this.startedAt = '',
    this.currentPeriodEnd = '',
    this.autoRenew = true,
    this.cancelledAt,
    this.gateway = '',
    this.createdAt = '',
  });

  String get formattedValidUntil {
    final dt = DateTime.tryParse(currentPeriodEnd)?.toLocal();
    if (dt == null) return currentPeriodEnd.isEmpty ? '-' : currentPeriodEnd;
    return DateFormat('d MMM yyyy').format(dt);
  }

  factory MembershipSubscriptionModel.fromJson(Map<String, dynamic> json) {
    final planRaw = json['plan'];
    return MembershipSubscriptionModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      plan: planRaw is Map
          ? MembershipPlanModel.fromJson(Map<String, dynamic>.from(planRaw))
          : null,
      status: (json['status'] ?? 'ACTIVE').toString(),
      isCurrentlyActive: json['is_currently_active'] == true,
      startedAt: (json['started_at'] ?? '').toString(),
      currentPeriodEnd: (json['current_period_end'] ?? '').toString(),
      autoRenew: json['auto_renew'] != false,
      cancelledAt: json['cancelled_at']?.toString(),
      gateway: (json['gateway'] ?? '').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
    );
  }
}

class MembershipSubscribeResponse {
  final MembershipSubscriptionModel? subscription;
  final String orderNumber;
  final String formattedAmount;
  final String paymentMethod;
  final String paymentStatus;

  const MembershipSubscribeResponse({
    this.subscription,
    this.orderNumber = '',
    this.formattedAmount = '',
    this.paymentMethod = '',
    this.paymentStatus = '',
  });

  String get planTitle =>
      subscription?.plan?.name ?? 'Monthly membership';

  String get amountPaid => formattedAmount.isNotEmpty
      ? formattedAmount
      : (subscription?.plan?.formattedPrice ?? '₹499');

  String get validUntil => subscription?.formattedValidUntil ?? '-';

  factory MembershipSubscribeResponse.fromJson(Map<String, dynamic> json) {
    final subRaw = json['subscription'];
    final orderRaw = json['payment_order'];
    final orderMap =
        orderRaw is Map ? Map<String, dynamic>.from(orderRaw) : const {};

    return MembershipSubscribeResponse(
      subscription: subRaw is Map
          ? MembershipSubscriptionModel.fromJson(
              Map<String, dynamic>.from(subRaw),
            )
          : null,
      orderNumber: (orderMap['order_number'] ?? '').toString(),
      formattedAmount:
          (orderMap['formatted_display_amount'] ?? '').toString(),
      paymentMethod: (orderMap['payment_method'] ?? '').toString(),
      paymentStatus: (orderMap['status'] ?? '').toString(),
    );
  }
}

class CurrentMembershipModel {
  final bool active;
  final MembershipSubscriptionModel? subscription;

  const CurrentMembershipModel({
    this.active = false,
    this.subscription,
  });

  factory CurrentMembershipModel.fromJson(Map<String, dynamic> json) {
    final subRaw = json['subscription'];
    return CurrentMembershipModel(
      active: json['active'] == true,
      subscription: subRaw is Map
          ? MembershipSubscriptionModel.fromJson(
              Map<String, dynamic>.from(subRaw),
            )
          : null,
    );
  }
}
