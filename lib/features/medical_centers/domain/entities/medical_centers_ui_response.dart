import 'package:app_health/features/core/domain/entities/meta/meta_ui_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_centers_response_model.dart';

class MedicalCentersUiResponse {
  final List<MedicalCenterModel> items;
  final MetaUiModel metaUiModel;

  MedicalCentersUiResponse(this.items, this.metaUiModel);

  MedicalCentersUiResponse.fromApiModel(MedicalCentersResponseModel model)
    : items = model.items,
      metaUiModel = MetaUiModel(
        currentPage: model.page,
        totalPages: model.pageSize > 0
            ? (model.totalCount / model.pageSize).ceil()
            : 1,
        total: model.totalCount,
      );
}
