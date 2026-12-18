import 'package:intl/intl.dart';

class DashboardChildSummary {
  const DashboardChildSummary({
    required this.id,
    required this.fullName,
    required this.status,
    required this.todayAttendanceStatus,
    required this.isLatePickup,
    this.nickname,
    this.packageName,
    this.checkInAt,
    this.checkOutAt,
  });

  final int id;
  final String fullName;
  final String? nickname;
  final String status;
  final String? packageName;
  final String todayAttendanceStatus; // not_arrived | checked_in | checked_out
  final String? checkInAt;
  final String? checkOutAt;
  final bool isLatePickup;

  String get attendanceLabel {
    switch (todayAttendanceStatus) {
      case 'checked_in':
        return 'Di Daycare';
      case 'checked_out':
        return isLatePickup ? 'Pulang (Terlambat)' : 'Sudah Pulang';
      case 'not_arrived':
      default:
        return 'Belum Masuk';
    }
  }

  factory DashboardChildSummary.fromJson(Map<String, dynamic> json) {
    return DashboardChildSummary(
      id: (json['id'] as num).toInt(),
      fullName: (json['full_name'] as String?) ?? '',
      nickname: json['nickname'] as String?,
      status: (json['status'] as String?) ?? 'active',
      packageName: json['package_name'] as String?,
      todayAttendanceStatus:
          (json['today_attendance_status'] as String?) ?? 'not_arrived',
      checkInAt: json['check_in_at'] as String?,
      checkOutAt: json['check_out_at'] as String?,
      isLatePickup: (json['is_late_pickup'] as bool?) ?? false,
    );
  }
}

class DashboardActivityPreview {
  const DashboardActivityPreview({
    required this.id,
    required this.title,
    required this.category,
    this.activityDate,
    this.activityTime,
  });

  final int id;
  final String title;
  final String category;
  final String? activityDate;
  final String? activityTime;

  factory DashboardActivityPreview.fromJson(Map<String, dynamic> json) {
    return DashboardActivityPreview(
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'Kegiatan',
      activityDate: json['activity_date'] as String?,
      activityTime: json['activity_time'] as String?,
    );
  }
}

class ParentDashboardModel {
  const ParentDashboardModel({
    required this.childrenCount,
    required this.children,
    required this.recentActivities,
    required this.unpaidInvoicesCount,
    required this.unpaidInvoicesTotal,
    required this.unreadNotificationsCount,
  });

  final int childrenCount;
  final List<DashboardChildSummary> children;
  final List<DashboardActivityPreview> recentActivities;
  final int unpaidInvoicesCount;
  final double unpaidInvoicesTotal;
  final int unreadNotificationsCount;

  String get formattedUnpaidTotal {
    final f = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return f.format(unpaidInvoicesTotal);
  }

  factory ParentDashboardModel.fromJson(Map<String, dynamic> json) {
    final rawChildren = (json['children'] as List<dynamic>?) ?? [];
    final rawActivities = (json['recent_activities'] as List<dynamic>?) ?? [];
    return ParentDashboardModel(
      childrenCount: (json['children_count'] as num?)?.toInt() ?? 0,
      children: rawChildren
          .map((e) => DashboardChildSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
      recentActivities: rawActivities
          .map(
            (e) => DashboardActivityPreview.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      unpaidInvoicesCount:
          (json['unpaid_invoices_count'] as num?)?.toInt() ?? 0,
      unpaidInvoicesTotal:
          (json['unpaid_invoices_total'] as num?)?.toDouble() ?? 0,
      unreadNotificationsCount:
          (json['unread_notifications_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class CaregiverDashboardModel {
  const CaregiverDashboardModel({
    required this.activeChildrenCount,
    required this.todayPresentCount,
    required this.todayNotPickedUpCount,
    required this.todayLatePickupCount,
    required this.pendingRegistrationsCount,
    required this.unpaidInvoicesCount,
    required this.unpaidInvoicesTotal,
    required this.unreadNotificationsCount,
  });

  final int activeChildrenCount;
  final int todayPresentCount;
  final int todayNotPickedUpCount;
  final int todayLatePickupCount;
  final int pendingRegistrationsCount;
  final int unpaidInvoicesCount;
  final double unpaidInvoicesTotal;
  final int unreadNotificationsCount;

  String get formattedUnpaidTotal {
    final f = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return f.format(unpaidInvoicesTotal);
  }

  factory CaregiverDashboardModel.fromJson(Map<String, dynamic> json) {
    return CaregiverDashboardModel(
      activeChildrenCount:
          (json['active_children_count'] as num?)?.toInt() ?? 0,
      todayPresentCount: (json['today_present_count'] as num?)?.toInt() ?? 0,
      todayNotPickedUpCount:
          (json['today_not_picked_up_count'] as num?)?.toInt() ?? 0,
      todayLatePickupCount:
          (json['today_late_pickup_count'] as num?)?.toInt() ?? 0,
      pendingRegistrationsCount:
          (json['pending_registrations_count'] as num?)?.toInt() ?? 0,
      unpaidInvoicesCount:
          (json['unpaid_invoices_count'] as num?)?.toInt() ?? 0,
      unpaidInvoicesTotal:
          (json['unpaid_invoices_total'] as num?)?.toDouble() ?? 0,
      unreadNotificationsCount:
          (json['unread_notifications_count'] as num?)?.toInt() ?? 0,
    );
  }
}
