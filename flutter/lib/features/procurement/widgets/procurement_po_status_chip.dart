import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/material_source.dart';
import '../../../data/models/purchase_order.dart';
import '../../../shared/widgets/app_status_chip.dart';

class ProcurementPoStatusChip extends StatelessWidget {
  const ProcurementPoStatusChip({
    super.key,
    required this.status,
    this.source,
    this.storeStatus,
  });

  final PurchaseOrderStatus status;
  final MaterialSource? source;

  /// The store's raw status for an own-store order; see
  /// [PurchaseOrderStatus.labelFor].
  final String? storeStatus;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (status) {
      PurchaseOrderStatus.released || PurchaseOrderStatus.purchased => (
        AppColors.textPrimary,
        AppColors.surfaceSunken,
      ),
      PurchaseOrderStatus.partiallyDelivered => (
        AppColors.textPrimary,
        AppColors.surfaceSunken,
      ),
      PurchaseOrderStatus.delivered => (
        AppColors.textSecondary,
        AppColors.surfaceSunken,
      ),
      PurchaseOrderStatus.cancelled => (
        AppColors.error,
        AppColors.errorContainer,
      ),
    };
    return AppStatusChip(
      label: status.labelFor(source, storeStatus: storeStatus),
      foreground: fg,
      background: bg,
    );
  }
}
