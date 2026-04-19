class MeetFilter {
  String? placeId;
  bool? getFavoritesOnly = false;
  bool? checkIsFavourite = false;
  int? minCompatibilityPercentage = 0;
  String? sortColumn = 'Compatibility';
  String? sortOrder = 'DESC';
  int? minAge;
  int? maxAge;
  String? gender;
  bool? isOnline;
  String? searchedPlace;
  double? radius;
  String? searchText;
  bool? isAppliedFilter = false;
  bool? hasProfilePhoto = false;
  String? interests;
  bool? returnLikedProfiles;
  bool? returnDislikedLikedProfiles;

  // Radius progression constants: 50 → 100 → 200 → 300 → 400 → 500
  static const List<double> RADIUS_PROGRESSION = [50, 100, 200, 300, 400, 500];
  static const double DEFAULT_RADIUS = 50;
  static const double MAX_RADIUS = 500;
  MeetFilter({this.isOnline, this.searchText, this.returnLikedProfiles, this.returnDislikedLikedProfiles});

  /// Checks if the radius can be expanded further
  /// Returns true if radius is null or less than maximum radius (500 miles)
  bool canExpandRadius() {
    return radius == null || radius! < MAX_RADIUS;
  }

  /// Gets the next radius value in the progression sequence
  /// Returns the next radius value based on current radius
  double getNextRadius() {
    double current = radius ?? DEFAULT_RADIUS;

    // Find the next radius in the progression
    for (double nextRadius in RADIUS_PROGRESSION) {
      if (nextRadius > current) {
        return nextRadius;
      }
    }

    // If we're already at or beyond max, return max
    return MAX_RADIUS;
  }

  /// Expands the radius to the next value in the progression
  /// Updates the radius field to the next value in sequence
  void expandRadius() {
    radius = getNextRadius();
  }

  /// Resets the radius to null (which defaults to 50 miles)
  void resetRadius() {
    radius = null;
  }

  /// Gets the effective radius value (returns default if null)
  int getEffectiveRadius() {
    return (radius ?? DEFAULT_RADIUS).toInt();
  }

  factory MeetFilter.fromJson(Map<String, dynamic> json) {
    return MeetFilter(
      isOnline: json['isOnline'] as bool?,
      searchText: json['searchText'] as String?,
      returnLikedProfiles: json['returnLikedProfiles'] as bool?,
      returnDislikedLikedProfiles: json['returnDislikedLikedProfiles'] as bool?,
    )
      ..placeId = json['placeId'] as String?
      ..getFavoritesOnly = json['getFavoritesOnly'] as bool? ?? false
      ..checkIsFavourite = json['checkIsFavourite'] as bool? ?? false
      ..minCompatibilityPercentage = json['minCompatibilityPercentage'] as int? ?? 0
      ..sortColumn = json['sortColumn'] as String? ?? null
      ..sortOrder = json['sortOrder'] as String? ?? null
      ..minAge = json['minAge'] as int?
      ..maxAge = json['maxAge'] as int?
      ..gender = json['gender'] as String?
      ..searchedPlace = json['searchedPlace'] as String?
      ..isAppliedFilter = json['isAppliedFilter'] as bool? ?? false
      ..hasProfilePhoto = json['hasProfilePhoto'] as bool? ?? false
      ..interests = json['interests'] as String?
      ..radius = (json['radius'] as num?)?.toDouble();
  }

  Map<String, dynamic> toJson() => {
        'placeId': placeId,
        'getFavoritesOnly': getFavoritesOnly,
        'checkIsFavourite': checkIsFavourite,
        'minCompatibilityPercentage': minCompatibilityPercentage,
        // Provide default sorting values to ensure API gets valid sort parameters
        'sortColumn': sortColumn,
        'sortOrder': sortOrder,
        'minAge': minAge,
        'maxAge': maxAge,
        'gender': gender,
        'isOnline': isOnline,
        'hasProfilePhoto': hasProfilePhoto,
        'interests': interests,
        'radius': radius?.toInt(),
        'searchText': searchText,
        'returnLikedProfiles': returnLikedProfiles,
        'returnDislikedLikedProfiles': returnDislikedLikedProfiles,
        'userFks': null,
        "getSynastry": null,
        "returnBlockedContacts": false,
        "checkIsMatch": null,
        "checkIsFollowee": null,
        "checkIsChatUser": null,
        "checkIsBlockedContact": null,
        "minLatitude": null,
        "maxLatitude": null,
        "minLongitude": null,
        "maxLongitude": null,
        "profilePrivacyType": null,
        "returnLimitedColumns": null,
      };
}
