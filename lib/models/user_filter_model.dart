class UserFilter {
  String? searchText;
  String? userFks;
  bool? checkIsMatch;
  String? placeId;
  bool? checkIsFavourite;
  UserFilter({this.placeId, this.searchText, this.checkIsFavourite, this.checkIsMatch, this.userFks});

  Map<String, dynamic> toJson() => {
        'searchText': searchText,
        // 'userFks': userFks != null ? userFks : null,
        // 'checkIsMatch': checkIsMatch != null ? checkIsMatch : null,
        // 'placeId': placeId != null ? placeId : null,
        // 'checkIsFavourite': checkIsFavourite != null ? checkIsFavourite : null,
      };
}
