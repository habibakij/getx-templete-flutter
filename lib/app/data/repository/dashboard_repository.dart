import 'package:getx_template/app/core/network/api_client.dart';
import 'package:getx_template/app/data/model/remote/response_model/scan_product_model.dart';

class DashboardRepository {
  Future<ScanProductModel?> getScanProduct() async {
    final res = await ApiService.to.get("", customBaseUrl: "https://fakestoreapi.com/products/1");
    if (res.statusCode == 200 || res.statusCode == 201) {
      return scanProductModelFromJson(res.toString());
    }
    return null;
  }
}
