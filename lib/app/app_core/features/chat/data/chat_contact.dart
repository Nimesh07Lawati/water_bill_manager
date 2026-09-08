// lib/app/app_core/features/chat/data/chat_contact.dart

import 'package:water_bill_manager/app/app_core/widgets/dashboard_widgets.dart'
    show committeePhone;
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/staff_model.dart';

/// One person in the chat list.
///
/// Staff rows are mapped straight off the staff list endpoint. The admin row
/// employees see is synthesised — see [ChatContact.committeeAdmin].
class ChatContact {
  const ChatContact({
    required this.id,
    required this.name,
    required this.roleLabel,
    this.subtitle = '',
    this.imgUrl = '',
    this.isAdmin = false,
  });

  final String id;
  final String name;

  /// 'Admin' or 'Staff' — shown as a small badge on the row.
  final String roleLabel;

  /// Employee code for staff, contact number for the admin. Falls back to
  /// the subtitle slot whenever the thread has no messages yet.
  final String subtitle;

  final String imgUrl;
  final bool isAdmin;

  factory ChatContact.fromStaff(StaffModel staff) => ChatContact(
    id: staff.id,
    name: staff.fullName,
    roleLabel: 'Staff',
    subtitle: staff.employeeCode.isNotEmpty
        ? staff.employeeCode
        : staff.contactNumber,
    imgUrl: staff.imgUrl,
  );

  // TODO(api): there's no endpoint that lists admin users — FilterStaff only
  // returns meter readers — so the committee admin an employee talks to is a
  // single synthetic contact built from the same constants the dashboards
  // use. Replace this with the real admin (or admins) once an endpoint
  // exists; the id is what keys the message thread, so keep it stable.
  static const committeeAdmin = ChatContact(
    id: 'committee-admin',
    name: 'Committee Admin',
    roleLabel: 'Admin',
    subtitle: committeePhone,
    isAdmin: true,
  );

  /// Up to two initials for the placeholder avatar, e.g. 'Ram Thapa' → 'RT'.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
