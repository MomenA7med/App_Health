import 'package:app_health/features/core/domain/entities/meta/meta_ui_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_centers_response_model.dart';

class OpticalCentersUiResponse {
  final List<OpticalCenterModel> items;
  final MetaUiModel metaUiModel;

  OpticalCentersUiResponse(this.items, this.metaUiModel);

  OpticalCentersUiResponse.fromApiModel(OpticalCentersResponseModel model)
    : items = model.items,
      metaUiModel = MetaUiModel(
        currentPage: model.page,
        totalPages: model.pageSize > 0
            ? (model.totalCount / model.pageSize).ceil()
            : 1,
        total: model.totalCount,
      );
}
