// lib/core/router/app_routes.dart
abstract class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const home = '/home';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';

  // Chat — shared by both shells; the contact list decides who shows up
  // based on the signed-in role.
  static const chat = '/chat';
  static const chatConversation = '/chat/conversation';

  // Employee shell
  static const employeeShell = '/employee';
  static const employeeProfile = '/employee/profile';
  static const employeeHome = '/employee/home';
  static const employeeConsumer = '/employee/consumerPage';
  static const employeeConsumerDetails = '/employee/consumerDetailPage';
  static const employeeQrscanner = '/employee/qrscanner';
  static const employeeCreateBill = '/employee/createBill';
  static const employeeBilling = '/employee/billing';
  static const employeePayment = '/employee/payment';
  static const employeeAddMeterReading = '/employee/addMeterReading';
  static const employeeAddHousehold = '/employee/addHousehold';
  static const employeeViewHousehold = '/employee/viewHousehold';
  static const employeeHouseholdLocation = '/employee/householdLocation';
  static const employeeMeterReadingList = '/employee/consumerMeterReadingList';
  static const employeeAddWaterPayment = '/employee/add-water-payment';
  static const employeeWaterReceipt = '/employee/view-water-receipt';
  static const employeeActivityList = '/employee/activity-list';

  // comitee shell
  static const adminShell = '/admin';
  static const adminProfile = '/admin/profile';
  static const adminHome = '/admin/home';
  static const adminConsumer = '/admin/consumers';
  static const adminFinance = '/admin/finance';
  static const adminReports = '/admin/reports';
  static const adminAddConsumer = '/admin/addConsumer';
  static const adminBillHistory = '/admin/bill-history';
  static const adminAddStaff = '/admin/add-staff';
  static const adminStaffList = '/admin/staff-list';

  // Profile sub-pages. Built out ahead of the endpoints that will back them,
  // so the navigation is real even where saving is not.
  static const adminEditProfile = '/admin/profile/edit';
  static const adminChangePassword = '/admin/profile/password';
  static const adminNotificationSettings = '/admin/profile/notifications';
  static const helpAndSupport = '/help-support';

  static const adminWaterBilling = '/admin/water-billing';
  static const adminWaterReceipt = '/admin/water-receipt';
  static const adminWaterPayment = '/admin/water-payment';
  static const adminAddWaterIncome = '/admin/add-water-income';
  static const adminAddWaterExpense = '/admin/add-water-expense';
}
