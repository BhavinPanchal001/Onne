class Location {
  String? description;
  String? place_id;
  String? name;

  Location(p, {this.place_id, this.description});
  Map<String, dynamic> toJson() => {
        'description': description,
        'place_id': place_id,
      };

  Location.fromJson(Map<String, dynamic> json) {
    try {
      name = json['name'];
      description = json['description'];
      place_id = json['place_id'];
    } catch (e) {
      print('Exception - locationModel.dart - Location.fromJson():' + e.toString());
    }
  }
}
