import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

/// Full-width, horizontally scrollable table styled for the admin area.
class AdminDataTable extends StatelessWidget {
  const AdminDataTable({super.key, required this.columns, required this.rows});

  final List<DataColumn> columns;
  final List<DataRow> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.cardRadius,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: DataTable(
                showCheckboxColumn: false,
                headingRowColor:
                    const WidgetStatePropertyAll(AppColors.lightGreen),
                headingTextStyle: AppTextStyles.labelMedium,
                dataTextStyle:
                    AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
                dataRowMinHeight: 60,
                dataRowMaxHeight: 72,
                columnSpacing: AppSpacing.x3l,
                columns: columns,
                rows: rows,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
