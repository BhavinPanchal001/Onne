class PendingInvitation {
  int? invitationId;
  String? requesteeEmail;
  String? profilePhotoUrl;
  String? status;
  DateTime? createdDate;
  DateTime? lastSentDate;
  int? requestSentCount;
  bool? sendEmailToRequestee;
  String? requesteeName;
  int? requestorId;
  int? requestId;
  PendingInvitation({
    this.invitationId,
    this.requesteeEmail,
    this.profilePhotoUrl,
    this.status,
    this.createdDate,
    this.lastSentDate,
    this.requesteeName,
    this.requestorId,
    this.requestId,
    this.requestSentCount,
    this.sendEmailToRequestee,
  });

  PendingInvitation.fromJson(Map<String, dynamic> json) {
    try {
      invitationId = json['invitationId'];
      requesteeEmail = json['RequesteeEmail'];
      profilePhotoUrl = json['profilePhotoUrl'];
      status = json['status'];
      createdDate = json['createdDate'] != null ? DateTime.parse(json['createdDate']) : null;
      lastSentDate = json['lastSentDate'] != null ? DateTime.parse(json['lastSentDate']) : null;
      requestSentCount = json['RequestSentCount'];
      sendEmailToRequestee = json['SendEmailToRequestee'];
    } catch (e) {
      print("Exception - PendingInvitation.fromJson(): $e");
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'requestId': requestId,
      'requestorId': requestorId,
      'requesteeName': requesteeName,
      'requesteeEmail': requesteeEmail,
      'requestSentCount': requestSentCount,
      'sendEmailToRequestee': sendEmailToRequestee,
    };
  }
}

// class PendingInvitationsResponse {
//   List<PendingInvitation>? invitations;
//   int? totalCount;
//   bool? hasMore;

//   PendingInvitationsResponse({
//     this.invitations,
//     this.totalCount,
//     this.hasMore,
//   });

//   PendingInvitationsResponse.fromJson(Map<String, dynamic> json) {
//     try {
//       invitations = json['invitations'] != null
//           ? List<PendingInvitation>.from(
//               json['invitations'].map((x) => PendingInvitation.fromJson(x)))
//           : [];
//       totalCount = json['totalCount'];
//       hasMore = json['hasMore'] ?? false;
//     } catch (e) {
//       print("Exception - PendingInvitationsResponse.fromJson(): $e");
//     }
//   }
// }
