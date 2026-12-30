import 'package:dio/dio.dart';

import '../../../core/error/exceptions.dart';
import '../../products/domain/product.dart';
import '../../pos_sale/domain/discount.dart';
import '../../pos_sale/domain/sale_receipt.dart';
import '../domain/active_pass.dart';
import '../domain/customer.dart';
import '../domain/kids_plan.dart';
import '../domain/parent_pass.dart';
import '../domain/customer_transaction.dart';
import '../domain/playing_child.dart';
import '../domain/pos_entry.dart';
import '../domain/promo_code_check.dart';
import '../domain/partner_package.dart';
import '../domain/subscription.dart';

/// One product line of a combined checkout: `qty` pieces of `productId`.
typedef CheckoutLine = ({String productId, int qty});

class TopupResult {
  const TopupResult({
    required this.balance,
    required this.transactionId,
    this.bonusUzs = 0,
  });

  /// Balance after the deposit AND the bonus.
  final int balance;

  /// Bonus the backend credited on top of the paid amount (0 for old servers).
  final int bonusUzs;
  final int transactionId;
}

abstract class PosAccountRemoteDataSource {
  Future<List<Customer>> searchCustomers(String query, {int page = 1});

  Future<Customer> createCustomer({
    required String phoneNumber,
    required String fullName,
  });

  Future<Child> addChild({
    required int customerId,
    required String firstName,
    String? lastName,
    required String birthDate,
  });

  /// Seats 1..[count] of the customer for a school class checked in by
  /// count — created on first use, the same ones reused on later visits.
  Future<List<Child>> ensureGroupSeats({
    required int customerId,
    required int count,
  });

  Future<Customer> updateCustomerName({
    required int customerId,
    required String fullName,
  }) => throw UnsupportedError('Customer name update is not implemented');

  Future<Child> updateChildName({
    required int customerId,
    required String childId,
    required String fullName,
  }) => throw UnsupportedError('Child name update is not implemented');

  /// [requestId] keys the top-up server-side: delivering the same request
  /// twice records ONE, so a retry after a lost response cannot charge again.
  Future<TopupResult> topup({
    required int customerId,
    required int amountUzs,
    required int cashUzs,
    required int cardUzs,
    required String requestId,
  });

  Future<List<KidsPlan>> listPlans();

  /// [replacePlan] is the cashier-confirmed plan switch — sent only after
  /// the conflict modal, never on the first attempt.
  Future<PosEntryResult> issuePlanEntry({
    required int customerId,
    required String planKey,
    required List<String> childIds,
    bool replacePlan = false,
  });

  /// Ticket-type products sold at the plan-entry checkout (socks etc.).
  Future<List<Product>> listProducts();

  /// The customer's currently-inside children with live due-so-far.
  Future<List<PlayingChild>> listPlaying(int customerId);

  /// One page of the customer's balance ledger, newest first.
  Future<CustomerTransactionsPage> listTransactions(
    int customerId, {
    int page = 1,
    int limit = 10,
  });

  /// Each child's still-valid day pass — the children-list plan badge.
  Future<List<ActivePass>> listActivePasses(int customerId);

  /// The plan switch each child would need for [planKey] (list price) —
  /// nothing is written. Lets the panel price an upgrade up front.
  Future<List<PosEntryConflict>> planSwitchQuote({
    required int customerId,
    required String planKey,
    required List<String> childIds,
  });

  /// The customer's free parent QR — idempotent per day, so re-tapping
  /// re-prints the same sticker.
  Future<ParentPass> issueParentPass(int customerId);

  /// The one-stop checkout: collected cash/card top the balance up, the
  /// products are debited FROM the balance, and the day passes are issued —
  /// the plan itself is billed at exit, not here. [entryDiscounts] maps
  /// childId → an entry-scoped `Discount.id` (absent = billed normally;
  /// 100% reproduces the old free-pass behavior); [companions] mints that
  /// many paid HAMROH stickers from the balance. [discountId] applies ONLY
  /// to the goods leg (`products`) — never to the plan/VIP or companion
  /// legs; omitted from the request entirely when null. [checkDiscountId]
  /// (Butun chek) discounts every child's pass; omitted when null so older
  /// backends never see it. [birthdayAges] maps childId → the age a child
  /// with a birthday discount turns today; sent beside that child's
  /// discount so the backend saves the birth date.
  Future<PosEntryResult> planEntryCheckout({
    required int customerId,
    required String? planKey,
    required List<String> childIds,
    required List<CheckoutLine> products,
    required int cashUzs,
    required int cardUzs,
    Map<String, String> entryDiscounts = const {},
    Map<String, int> birthdayAges = const {},
    int companions = 0,
    String? discountId,
    ({String code, List<String> childIds})? promoCode,
    String? checkDiscountId,
    bool replacePlan = false,
    List<String> subscriptionChildIds = const [],
    List<String> partnerPackageChildIds = const [],
  });

  /// `GET /v1/pos/subscriptions` — subscription types sellable at this
  /// branch, with this branch's effective price.
  Future<List<SellableSubscriptionPlan>> listSellableSubscriptions();

  /// `GET /v1/pos/customers/:id/subscriptions` — the customer's children's
  /// LIVE subscriptions and whether each can be used here today.
  Future<List<CustomerSubscription>> listCustomerSubscriptions(int customerId);

  /// `GET /v1/pos/customers/:id/partner-packages` — the family's live
  /// partner packages (shared child entries), oldest expiry first.
  Future<List<CustomerPartnerPackage>> listCustomerPartnerPackages(
    int customerId,
  );

  /// `POST /v1/pos/customers/:id/subscriptions` — sells [subscriptionPlanId]
  /// to [childId]. Collected [topupCashUzs]/[topupCardUzs] are credited as a
  /// normal top-up first, then the price is debited from the balance; with
  /// [useToday] today's pass is issued from the new subscription.
  Future<SubscriptionSaleResult> sellSubscription({
    required int customerId,
    required String childId,
    required String subscriptionPlanId,
    required int topupCashUzs,
    required int topupCardUzs,
    required bool useToday,
  });

  /// `POST /v1/pos/promo-codes/verify` — what a promo code is worth and,
  /// for a partner code, whose it is. Read-only; [code] is normalised. Pass
  /// [customerId] for a blogger code with a customer open — the server then
  /// refuses one that customer already redeemed
  /// (`PROMO_CODE_ALREADY_USED_BY_CUSTOMER`).
  Future<PromoCodeCheck> verifyPromoCode(String code, {int? customerId});

  /// `GET /v1/pos/promo-codes?customerId=` — the customer's redeemable
  /// partner codes, so the cashier picks one instead of typing it.
  Future<List<CustomerPromoCode>> fetchCustomerPromoCodes(int customerId);

  /// Server-owned terminal pricing (currently the HAMROH companion price) —
  /// so a price change never needs an app re-release.
  Future<int> fetchCompanionPriceUzs();

  /// Active discount catalog — same endpoint and best-effort contract as
  /// `PosSaleRemoteDataSource.fetchDiscounts`: a failure just hides the
  /// picker, it never blocks the plan-entry checkout. [scope] selects the
  /// goods-cart catalog (default) or the per-child entry catalog.
  Future<List<Discount>> fetchDiscounts({
    DiscountScope scope = DiscountScope.goods,
  });
}

class PosAccountRemoteDataSourceImpl implements PosAccountRemoteDataSource {
  PosAccountRemoteDataSourceImpl(this.dio);

  final Dio dio;

  @override
  Future<List<Customer>> searchCustomers(String query, {int page = 1}) async {
    final response = await _request(
      () => dio.get(
        '/v1/pos/customers',
        queryParameters: {
          if (query.trim().isNotEmpty) 'query': query.trim(),
          'page': page,
          'limit': 50,
        },
      ),
    );
    return (response as List)
        .map((json) => _customerFromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Customer> createCustomer({
    required String phoneNumber,
    required String fullName,
  }) async {
    final response = await _request(
      () => dio.post(
        '/v1/pos/customers',
        data: {'phoneNumber': phoneNumber, 'fullName': fullName},
      ),
    );
    return _customerFromJson(response as Map<String, dynamic>);
  }

  @override
  Future<Child> addChild({
    required int customerId,
    required String firstName,
    String? lastName,
    required String birthDate,
  }) async {
    final response = await _request(
      () => dio.post(
        '/v1/pos/customers/$customerId/children',
        data: {
          'firstName': firstName,
          if (lastName != null && lastName.isNotEmpty) 'lastName': lastName,
          'birthDate': birthDate,
        },
      ),
    );
    return _childFromJson(response as Map<String, dynamic>);
  }

  @override
  Future<List<Child>> ensureGroupSeats({
    required int customerId,
    required int count,
  }) async {
    final response = await _request(
      () => dio.post(
        '/v1/pos/customers/$customerId/group-seats',
        data: {'count': count},
      ),
    );
    return [
      for (final seat in response as List<dynamic>)
        _childFromJson(seat as Map<String, dynamic>),
    ];
  }

  @override
  Future<Customer> updateCustomerName({
    required int customerId,
    required String fullName,
  }) async {
    final response = await _request(
      () => dio.patch(
        '/v1/pos/customers/$customerId',
        data: {'fullName': fullName.trim()},
      ),
    );
    return _customerFromJson(response as Map<String, dynamic>);
  }

  @override
  Future<Child> updateChildName({
    required int customerId,
    required String childId,
    required String fullName,
  }) async {
    final response = await _request(
      () => dio.patch(
        '/v1/pos/customers/$customerId/children/$childId',
        data: {'fullName': fullName.trim()},
      ),
    );
    return _childFromJson(response as Map<String, dynamic>);
  }

  @override
  Future<TopupResult> topup({
    required int customerId,
    required int amountUzs,
    required int cashUzs,
    required int cardUzs,
    required String requestId,
  }) async {
    final response = await _request(
      () => dio.post(
        '/v1/pos/customers/$customerId/topup',
        data: {
          'amountUzs': amountUzs,
          'cashUzs': cashUzs,
          'cardUzs': cardUzs,
          'requestId': requestId,
        },
      ),
    );
    final map = response as Map<String, dynamic>;
    return TopupResult(
      balance: map['balance'] as int,
      transactionId: map['transactionId'] as int,
      bonusUzs: (map['bonusUzs'] as int?) ?? 0,
    );
  }

  @override
  Future<List<KidsPlan>> listPlans() async {
    // `kinds=flat_hour` opts in to the 1 soat and custom flat_hour plans. The backend hides them
    // from builds that don't ask — they would sell it as Standard.
    final response = await _request(
      () => dio.get('/v1/pos/plans', queryParameters: {'kinds': 'flat_hour'}),
    );
    return (response as List)
        .map((json) => _kidsPlanFromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<PosEntryResult> issuePlanEntry({
    required int customerId,
    required String planKey,
    required List<String> childIds,
    bool replacePlan = false,
  }) async {
    // No `kinds` opt-in here: this route only re-prints a live pass or
    // switches TO VIP (conflict dialog). A fresh 1 soat sale always goes
    // through `planEntryCheckout`; the backend refuses one here.
    final response = await _request(
      () => dio.post(
        '/v1/pos/customers/$customerId/plan-entry',
        data: {
          'planKey': planKey,
          'childIds': childIds,
          if (replacePlan) 'replacePlan': true,
        },
      ),
    );
    final map = response as Map<String, dynamic>;
    return PosEntryResult(
      entries: (map['entries'] as List)
          .map((json) => _posEntryFromJson(json as Map<String, dynamic>))
          .toList(),
      conflicts: _conflictsFromJson(map),
      failures: (map['failures'] as List)
          .map((json) => _posEntryFailureFromJson(json as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Future<List<Product>> listProducts() async {
    final response = await _request(() => dio.get('/v1/pos/products'));
    return (response as List)
        .map((json) => _productFromJson(json as Map<String, dynamic>))
        .toList();
  }

  // Same item shape as the Savdo catalog — photo and the "Qo'shimcha" flag
  // included.
  Product _productFromJson(Map<String, dynamic> json) => Product.fromJson(json);

  @override
  Future<CustomerTransactionsPage> listTransactions(
    int customerId, {
    int page = 1,
    int limit = 10,
  }) async {
    final response =
        await _request(
              () => dio.get(
                '/v1/pos/customers/$customerId/transactions',
                queryParameters: {'page': page, 'limit': limit},
              ),
            )
            as Map<String, dynamic>;
    return CustomerTransactionsPage(
      items: (response['items'] as List)
          .map((json) => _transactionFromJson(json as Map<String, dynamic>))
          .toList(),
      total: response['total'] as int,
    );
  }

  CustomerTransaction _transactionFromJson(Map<String, dynamic> json) =>
      CustomerTransaction(
        id: json['id'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
        kind: json['kind'] as String,
        type: json['transactionType'] as String,
        status: json['status'] as String,
        amountUzs: json['amountUzs'] as int,
        note: json['note'] as String?,
        cashierName: json['cashierName'] as String?,
      );

  @override
  Future<List<PlayingChild>> listPlaying(int customerId) async {
    final response = await _request(
      () => dio.get('/v1/pos/customers/$customerId/playing'),
    );
    return (response as List)
        .map((json) => _playingChildFromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<ActivePass>> listActivePasses(int customerId) async {
    final response = await _request(
      () => dio.get('/v1/pos/customers/$customerId/active-passes'),
    );
    return (response as List)
        .map((json) => _activePassFromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<PosEntryConflict>> planSwitchQuote({
    required int customerId,
    required String planKey,
    required List<String> childIds,
  }) async {
    final response = await _request(
      () => dio.post(
        '/v1/pos/customers/$customerId/plan-switch-quote',
        data: {'planKey': planKey, 'childIds': childIds},
      ),
    );
    return (response as List)
        .map((json) => _posEntryConflictFromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ParentPass> issueParentPass(int customerId) async {
    final response = await _request(
      () => dio.post('/v1/pos/customers/$customerId/parent-pass'),
    );
    final map = response as Map<String, dynamic>;
    return ParentPass(
      code: map['code'] as String,
      expiresAt: DateTime.parse(map['expiresAt'] as String).toLocal(),
      customerName: map['customerName'] as String,
    );
  }

  ActivePass _activePassFromJson(Map<String, dynamic> json) {
    return ActivePass(
      childId: json['childId'] as String,
      planKey: json['planKey'] as String?,
      planLabel: json['planLabel'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String).toLocal(),
      // Absent on older backends — badge simply shows 0 until redeploy.
      dueTodayUzs: json['dueTodayUzs'] as int? ?? 0,
      freeReason: json['freeReason'] as String?,
      discountId: json['discountId'] as String?,
      discountName: json['discountName'] as String?,
      // Absent on older backends: every listed pass is live there.
      hourEnded: json['hourEnded'] as bool? ?? false,
    );
  }

  PlayingChild _playingChildFromJson(Map<String, dynamic> json) {
    return PlayingChild(
      childId: json['childId'] as String,
      childName: json['childName'] as String,
      planName: json['planName'] as String,
      planKind: json['planKind'] as String,
      enteredAt: DateTime.parse(json['enteredAt'] as String).toLocal(),
      minutes: json['minutes'] as int,
      dueUzs: json['dueUzs'] as int,
      discountId: json['discountId'] as String?,
      discountName: json['discountName'] as String?,
    );
  }

  @override
  Future<PosEntryResult> planEntryCheckout({
    required int customerId,
    required String? planKey,
    required List<String> childIds,
    required List<CheckoutLine> products,
    required int cashUzs,
    required int cardUzs,
    Map<String, String> entryDiscounts = const {},
    Map<String, int> birthdayAges = const {},
    int companions = 0,
    String? discountId,
    ({String code, List<String> childIds})? promoCode,
    String? checkDiscountId,
    bool replacePlan = false,
    List<String> subscriptionChildIds = const [],
    List<String> partnerPackageChildIds = const [],
  }) async {
    final response = await _request(
      () => dio.post(
        '/v1/pos/customers/$customerId/plan-entry-checkout',
        // The same opt-in as `listPlans`: without it the backend refuses a
        // fresh 1 soat sale (KIDS_PLAN_NOT_FOUND). It only gates opt-in
        // kinds — Standard/VIP checkouts are unaffected.
        queryParameters: {'kinds': 'flat_hour'},
        data: {
          // No children (HAMROH / extras only) → no plan either.
          'planKey': ?planKey,
          'childIds': childIds,
          'products': [
            for (final line in products)
              {'productId': line.productId, 'qty': line.qty},
          ],
          'cashUzs': cashUzs,
          'cardUzs': cardUzs,
          // Omitted when unused so older backends never see the field.
          if (entryDiscounts.isNotEmpty)
            'entryDiscounts': [
              for (final entry in entryDiscounts.entries)
                {
                  'childId': entry.key,
                  'discountId': entry.value,
                  'birthdayAge': ?birthdayAges[entry.key],
                },
            ],
          if (companions > 0) 'companions': companions,
          'discountId': ?discountId,
          if (promoCode != null)
            'promoCode': {
              // A code picked from the list is a reference (see
              // promoCodeRefOf): the server wants its id, not text.
              if (promoCodeIdOf(promoCode.code) case final id?)
                'codeId': id
              else
                'code': promoCode.code,
              'childId': promoCode.childIds.first,
              // Only a per-visit code goes to several children; the field is
              // left out otherwise, so an older server still accepts it.
              if (promoCode.childIds.length > 1) 'childIds': promoCode.childIds,
            },
          'checkDiscountId': ?checkDiscountId,
          if (replacePlan) 'replacePlan': true,
          // Children entering on their subscription (0 so'm) — omitted when
          // none so older backends never see the field.
          if (subscriptionChildIds.isNotEmpty)
            'subscriptionChildIds': subscriptionChildIds,
          // Children entering on the family's partner package (0 so'm) —
          // omitted when none so older backends never see the field.
          if (partnerPackageChildIds.isNotEmpty)
            'partnerPackageChildIds': partnerPackageChildIds,
        },
      ),
    );
    final map = response as Map<String, dynamic>;
    return PosEntryResult(
      entries: (map['entries'] as List)
          .map((json) => _posEntryFromJson(json as Map<String, dynamic>))
          .toList(),
      conflicts: _conflictsFromJson(map),
      failures: (map['failures'] as List)
          .map((json) => _posEntryFailureFromJson(json as Map<String, dynamic>))
          .toList(),
      // Absent on older backends — parsed defensively as "none".
      companionPasses: ((map['companionPasses'] as List?) ?? const [])
          .map((json) => _companionPassFromJson(json as Map<String, dynamic>))
          .toList(),
      balance: map['balance'] as int?,
      productSale: map['productSale'] == null
          ? null
          : SaleReceipt.fromJson(map['productSale'] as Map<String, dynamic>),
      productsTotalUzs: (map['productsTotalUzs'] as int?) ?? 0,
      promoCode: map['promoCode'] == null
          ? null
          : PromoCodeOutcome.fromJson(map['promoCode'] as Map<String, dynamic>),
      cashback: SaleCashback.tryFromJson(map['cashback']),
      entrySale: EntrySalePayment.tryFromJson(map['entrySale']),
      paidAdmission: map['paidAdmission'] == true,
    );
  }

  @override
  Future<List<SellableSubscriptionPlan>> listSellableSubscriptions() async {
    final response = await _request(() => dio.get('/v1/pos/subscriptions'));
    return SellableSubscriptionPlan.listFromJson(response);
  }

  @override
  Future<List<CustomerSubscription>> listCustomerSubscriptions(
    int customerId,
  ) async {
    final response = await _request(
      () => dio.get('/v1/pos/customers/$customerId/subscriptions'),
    );
    return CustomerSubscription.listFromJson(response);
  }

  @override
  Future<List<CustomerPartnerPackage>> listCustomerPartnerPackages(
    int customerId,
  ) async {
    final response = await _request(
      () => dio.get('/v1/pos/customers/$customerId/partner-packages'),
    );
    return CustomerPartnerPackage.listFromJson(response);
  }

  @override
  Future<SubscriptionSaleResult> sellSubscription({
    required int customerId,
    required String childId,
    required String subscriptionPlanId,
    required int topupCashUzs,
    required int topupCardUzs,
    required bool useToday,
  }) async {
    final response = await _request(
      () => dio.post(
        '/v1/pos/customers/$customerId/subscriptions',
        // Today's pass may be a 1 soat one — same opt-in as the checkout.
        queryParameters: {'kinds': 'flat_hour'},
        data: {
          'childId': childId,
          'subscriptionPlanId': subscriptionPlanId,
          'topupCashUzs': topupCashUzs,
          'topupCardUzs': topupCardUzs,
          'useToday': useToday,
        },
      ),
    );
    return SubscriptionSaleResult.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  @override
  Future<PromoCodeCheck> verifyPromoCode(String code, {int? customerId}) async {
    final response = await _request(
      () => dio.post(
        '/v1/pos/promo-codes/verify',
        data: {
          if (promoCodeIdOf(code) case final id?)
            'codeId': id
          else
            'code': code,
          'customerId': ?customerId,
        },
      ),
    );
    return PromoCodeCheck.fromJson(code, response as Map<String, dynamic>);
  }

  @override
  Future<List<CustomerPromoCode>> fetchCustomerPromoCodes(
    int customerId,
  ) async {
    final response = await _request(
      () => dio.get(
        '/v1/pos/promo-codes',
        queryParameters: {'customerId': customerId},
      ),
    );
    return (response as List)
        .map((json) => CustomerPromoCode.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Discount>> fetchDiscounts({
    DiscountScope scope = DiscountScope.goods,
  }) async {
    final response = await _request(
      () => dio.get('/v1/pos/discounts', queryParameters: {'scope': scope.key}),
    );
    return (response as List)
        .map((json) => Discount.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  CompanionPass _companionPassFromJson(Map<String, dynamic> json) {
    return CompanionPass(
      code: json['code'] as String,
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.parse(json['expiresAt'] as String).toLocal(),
    );
  }

  @override
  Future<int> fetchCompanionPriceUzs() async {
    final response = await _request(() => dio.get('/v1/pos/config'));
    return (response as Map<String, dynamic>)['companionPriceUzs'] as int;
  }

  /// Absent on older backends — parsed defensively as "no conflicts".
  List<PosEntryConflict> _conflictsFromJson(Map<String, dynamic> map) {
    return ((map['conflicts'] as List?) ?? const [])
        .map((json) => _posEntryConflictFromJson(json as Map<String, dynamic>))
        .toList();
  }

  PosEntryConflict _posEntryConflictFromJson(Map<String, dynamic> json) {
    return PosEntryConflict(
      childId: json['childId'] as String,
      currentPlanKey: json['currentPlanKey'] as String?,
      currentPlanLabel: json['currentPlanLabel'] as String,
      requestedPlanKey: json['requestedPlanKey'] as String,
      isInside: json['isInside'] as bool,
      accruedDueUzs: json['accruedDueUzs'] as int,
      switchable: json['switchable'] as bool,
      upgradeCreditUzs: (json['upgradeCreditUzs'] as int?) ?? 0,
      upgradeDueUzs: json['upgradeDueUzs'] as int?,
    );
  }

  Future<dynamic> _request(Future<Response> Function() call) async {
    try {
      final response = await call();
      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      }
      throw ServerException.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException.fromJson(e.response?.data);
    }
  }

  Child _childFromJson(Map<String, dynamic> json) {
    return Child(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String?,
      birthDate: DateTime.parse(json['birthDate'] as String),
      groupSeat: (json['groupSeat'] as num?)?.toInt(),
    );
  }

  Customer _customerFromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as int,
      phoneNumber: json['phoneNumber'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String?,
      balance: json['balance'] as int,
      children: (json['children'] as List)
          .map((child) => _childFromJson(child as Map<String, dynamic>))
          .toList(),
    );
  }

  KidsPlan _kidsPlanFromJson(Map<String, dynamic> json) {
    return KidsPlan(
      key: json['key'] as String,
      name: json['name'] as String,
      kind: switch (json['kind']) {
        'flat_day' => KidsPlanKind.flatDay,
        'flat_hour' => KidsPlanKind.flatHour,
        _ => KidsPlanKind.perMinuteTiers,
      },
      firstMinuteUzs: json['firstMinuteUzs'] as int?,
      secondMinuteUzs: json['secondMinuteUzs'] as int?,
      extraMinuteUzs: json['extraMinuteUzs'] as int?,
      flatUzs: json['flatUzs'] as int?,
      durationMinutes: json['durationMinutes'] as int?,
      isVip: json['isVip'] == true,
    );
  }

  PosEntry _posEntryFromJson(Map<String, dynamic> json) =>
      PosEntry.fromJson(json);

  PosEntryFailure _posEntryFailureFromJson(Map<String, dynamic> json) {
    final code = json['code'] as String;
    return PosEntryFailure(
      childId: json['childId'] as String,
      code: code,
      // Backend failure messages are English; the codes the cashier can
      // actually act on get an Uzbek text here.
      message: switch (code) {
        'VIP_PREPAYMENT_REQUIRED' =>
          "VIP uchun balans yetarli emas — avval to'lov qabul qiling",
        'PLAN_SWITCH_BALANCE_INSUFFICIENT' =>
          "Balans yetarli emas — avval balansni to'ldiring",
        'GATE_PASS_DISCOUNT_CONFLICT' =>
          "Bu bolada allaqachon boshqa chegirma bilan faol propusk mavjud",
        'PROMO_CODE_CHILD_HAS_PASS' =>
          "Promokod faqat yangi propuskka qo'llanadi — bolada bugun propusk bor",
        'SUBSCRIPTION_NOT_USABLE' =>
          "Obunadan bugun foydalanib bo'lmaydi — oddiy tarif bilan soting",
        'PARTNER_PACKAGE_NOT_USABLE' =>
          "Paketdan foydalanib bo'lmaydi — oddiy tarif bilan soting",
        _ => json['message'] as String,
      },
    );
  }
}
