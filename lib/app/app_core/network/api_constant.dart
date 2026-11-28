class ApiConstants {
  ApiConstants._();

  static const baseUrl = "https://elitespacenepal.premiumasp.net/api/";

  /// Host root that server-generated files (household QR images, uploads)
  /// are served from.
  ///
  /// Those paths come back relative to the host — `/khaneypani/<id>.png` —
  /// not relative to [baseUrl]'s `/api/` segment, so the suffix is stripped
  /// once here instead of at every call site.
  static final fileBaseUrl = baseUrl.replaceFirst(RegExp(r'/?api/?$'), '');

  /// Resolves a server-relative file [path] into an absolute URL.
  ///
  /// Returns an already-absolute [path] untouched, so a backend that starts
  /// returning full URLs needs no change here.
  static String fileUrl(String path) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return '$fileBaseUrl/${trimmed.replaceFirst(RegExp(r'^/+'), '')}';
  }

  static const login = "Authentication/login";

  //admin api
  static const addStaff = "KhaneyPaniStaff/AddStaff";
  static const addWaterPayment = "KhaneyPaniFinance/AddWaterPayment";
  static const addWaterBilling = "KhaneyPaniFinance/AddWaterBilling";
  static const addWaterReceipt = "KhaneyPaniFinance/AddWaterReceipt";
  static const filterStaff = "KhaneyPaniStaff/FilterStaff";
  static const filterWaterBilling = "KhaneyPaniFinance/FilterWaterBilling";
  static const filterWaterReceipt = "KhaneyPaniFinance/FilterWaterReceipt";
  static const filterWaterPayment = "KhaneyPaniFinance/FilterWaterPayment";
  //employee api
  static const filterWaterTariffPlan = "KhaneyPaniSetUp/FilterWaterTariffPlan";
  static const filterWaterRateSlab = "KhaneyPaniSetUp/FilterWaterRateSlab";

  /// Bands of one rate slab, by `?rateSlabId=`. Note the sibling above
  /// lists slabs; this returns the unit ranges and rates inside one.
  static const waterRateSlab = "KhaneyPaniSetUp/WaterRateSlab";
  static const addConsumer = "KhaneyPaniConsumer/AddConsumer";
  static const filterConsumer = "KhaneyPaniConsumer/FilterConsumer";
  static const addHousehold = "KhaneyPaniHouseHolds/AddHouseHolds";
  static const filterHousehold = "KhaneyPaniHouseHolds/FilterHouseHolds";
  static const addMeterReading = "KhaneyPaniHouseHolds/AddMeterReading";
  static const filterMeterReading = "KhaneyPaniHouseHolds/MeterReading";

  /// Both take the record id as a trailing path segment, not a query param:
  /// `.../DeleteHousehold/{id}`, `.../UpdateHousehold/{id}`.
  static const deleteHousehold = "KhaneyPaniHouseHolds/DeleteHousehold";
  static const updateHousehold = "KhaneyPaniHouseHolds/UpdateHousehold";
  static const deleteMeterReading = "KhaneyPaniHouseHolds/DeleteMeterReading";
  static const updateMeterReading = "KhaneyPaniHouseHolds/UpdateMeterReading";
  static const transactionDetailsByHousehold =
      "KhaneyPaniFinance/TransactionDetailsByHouseHolds";
  static const filterWaterIncome = "KhaneyPaniFinance/FilterWaterIncome";
  static const filterWaterExpenses = "KhaneyPaniFinance/FilterWaterExpenses";
  static const filterWaterIncomeSource =
      "KhaneyPaniFinance/FilterWaterIncomeSource";
  static const filterWaterExpensesCategory =
      "KhaneyPaniFinance/FilterWaterExpensesCategory";
  static const addWaterIncome = "KhaneyPaniFinance/AddWaterIncome";
  static const addWaterExpenses = "KhaneyPaniFinance/AddWaterExpenses";

  //roles api
  static const allRoles = "Authentication/all-roles";
}
