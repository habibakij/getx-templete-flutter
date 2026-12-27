import 'package:getx_template/app/core/constants/app_constants.dart';
import 'package:getx_template/app/core/network/api_client.dart';
import 'package:getx_template/app/core/network/api_endpoint.dart';
import 'package:getx_template/app/data/model/remote/response_model/post_model.dart';

class TaskRepository {
  Future<List<PostModel>?> getPosts({int page = 1, int limit = AppConstants.postPageSize}) async {
    final res = await ApiService.to.get(
      ApiEndpoints.posts,
      query: {'_page': page, '_limit': limit},
    );
    if ((res.statusCode == 200 || res.statusCode == 201) && res.data is List) {
      return postModelFromList(res.data as List<dynamic>);
    }
    return null;
  }
}
