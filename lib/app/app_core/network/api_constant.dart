class ApiConstants {
  ApiConstants._();

  static const baseUrl = "https://schoolapp.netraverselabs.com/api/";

  static const login = "Authentication/login";

  //admin api
  static const addStaff = "KhaneyPaniStaff/AddStaff";
  static const filterStaff = "KhaneyPaniStaff/FilterStaff";

  //employee api
  static const addConsumer = "KhaneyPaniConsumer/AddConsumer";
  static const filterConsumer = "KhaneyPaniConsumer/FilterConsumer";
  static const addHousehold = "KhaneyPaniHouseHolds/AddHouseHolds";
  static const filterHousehold = "KhaneyPaniHouseHolds/FilterHouseHolds";
  static const addMeterReading = "KhaneyPaniHouseHolds/AddMeterReading";
  static const filterMeterReading = "KhaneyPaniHouseHolds/MeterReading";
  static const transactionDetailsByHousehold =
      "KhaneyPaniFinance/TransactionDetailsByHouseHolds";
  static const filterWaterBilling = "KhaneyPaniFinance/FilterWaterBilling";
}
