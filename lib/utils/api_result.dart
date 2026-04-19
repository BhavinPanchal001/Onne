class APIResult<T> {
  int? errorId;
  // bool isDisplayMessage;
  String? errorMessage;
  T? data;
  // int totalRecords;
  // dynamic value;
  // Error error;

  APIResult({
    this.errorId,
    //  this.isDisplayMessage,
    this.errorMessage,
    this.data,
    // this.totalRecords,
    // this.value,
    //   this.error,
  });

  factory APIResult.fromJson(Map<String, dynamic> json, T _data) => new APIResult(
        errorId: json.containsKey('errorId') ? json["errorId"] : null,
        //  isDisplayMessage: json['isDisplayMessage'],
        errorMessage: json.containsKey('errorMessage') ? json["errorMessage"] : null,
        data: _data,
        // totalRecords: json["totalRecords"] != null ? json["totalRecords"] : null,
        // value: json["value"] == null ? null : json["value"],
        //   error: json["error"] != null ? Error.fromJson(json["error"]) : null,
      );
}

class Error {
  String? apiName;
  String? apiType;
  String? fileName;
  dynamic functionName;
  dynamic lineNumber;
  dynamic typeName;
  String? stack;

  Error({
    this.apiName,
    this.apiType,
    this.fileName,
    this.functionName,
    this.lineNumber,
    this.typeName,
    this.stack,
  });

  factory Error.fromJson(Map<String, dynamic> json) => new Error(
        apiName: json["apiName"],
        apiType: json["apiType"],
        fileName: json["fileName"],
        functionName: json["functionName"],
        lineNumber: json["lineNumber"],
        typeName: json["typeName"],
        stack: json["stack"],
      );
}
