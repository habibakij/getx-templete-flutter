// To parse this JSON data, do
//
//     final posts = postModelFromList(response.data);

List<PostModel> postModelFromList(List<dynamic> data) =>
    data.map((x) => PostModel.fromJson(x as Map<String, dynamic>)).toList();

class PostModel {
  final int? userId;
  final int? id;
  final String? title;
  final String? body;

  PostModel({
    this.userId,
    this.id,
    this.title,
    this.body,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) => PostModel(
        userId: json["userId"],
        id: json["id"],
        title: json["title"],
        body: json["body"],
      );

  Map<String, dynamic> toJson() => {
        "userId": userId,
        "id": id,
        "title": title,
        "body": body,
      };
}
