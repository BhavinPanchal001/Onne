class MatchFilter {
  String? searchText;
  String? gender;
  int? minCompatibilityPercentage;
  bool? checkIsMatch;
  MatchFilter({this.checkIsMatch, this.gender, this.searchText, this.minCompatibilityPercentage});
  Map<String, dynamic> toJson() => {
        'searchText': searchText,
        // 'gender': gender != null ? gender : null,
        // 'checkIsMatch': checkIsMatch != null ? checkIsMatch : null,
        // 'minCompatibilityPercentage': minCompatibilityPercentage != null ? minCompatibilityPercentage : null,
      };
}
