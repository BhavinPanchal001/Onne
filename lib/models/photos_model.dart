class Photos {
  int? userFk;
  bool? isLimitReached;
  List<PhotosModel>? photos = [];
  Photos({this.isLimitReached, this.userFk, this.photos});

  Photos.fromJson(Map<String, dynamic> json) {
    try {
      userFk = json['userFk'];
      isLimitReached = json['isLimitReached'];
      photos = json['photos'] != null
          ? List<PhotosModel>.from(
              json['photos'].map((x) => PhotosModel.fromJson(x)))
          : null;
    } catch (e) {
      print("Exception - photosModel.dart - Photos.fromJson():" + e.toString());
    }
  }
}

class PhotosModel {
  int? id;
  String? url;
  PhotosModel({this.id, this.url});

  PhotosModel.fromJson(Map<String, dynamic> json) {
    try {
      id = json['id'];
      url = json['url'];
    } catch (e) {
      print("Exception - photosModel.dart - PhotosModel.fromJson():" +
          e.toString());
    }
  }
}
