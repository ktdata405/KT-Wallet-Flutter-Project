class WalletCard {
  final String id;
  final String title;
  final String category;
  final String holderName;
  final String idNumber;
  final String issueDate;
  final String expiryDate;
  final String notes;
  final String? frontPath;
  final String? backPath;
  final String? frontDriveFileId;
  final String? backDriveFileId;
  final bool favorite;
  final String createdAt;
  final String updatedAt;

  const WalletCard({
    required this.id, required this.title, required this.category,
    required this.holderName, required this.idNumber, required this.issueDate,
    required this.expiryDate, required this.notes, this.frontPath, this.backPath,
    this.frontDriveFileId, this.backDriveFileId, this.favorite = false,
    required this.createdAt, required this.updatedAt,
  });

  WalletCard copyWith({String? frontDriveFileId, String? backDriveFileId, bool? favorite}) => WalletCard(
    id:id,title:title,category:category,holderName:holderName,idNumber:idNumber,
    issueDate:issueDate,expiryDate:expiryDate,notes:notes,frontPath:frontPath,backPath:backPath,
    frontDriveFileId:frontDriveFileId ?? this.frontDriveFileId,
    backDriveFileId:backDriveFileId ?? this.backDriveFileId,
    favorite:favorite ?? this.favorite,createdAt:createdAt,updatedAt:updatedAt,
  );

  Map<String, Object?> toMap() => {
    'id':id,'title':title,'category':category,'holderName':holderName,'idNumber':idNumber,
    'issueDate':issueDate,'expiryDate':expiryDate,'notes':notes,'frontPath':frontPath,
    'backPath':backPath,'frontDriveFileId':frontDriveFileId,'backDriveFileId':backDriveFileId,
    'favorite':favorite ? 1 : 0,'createdAt':createdAt,'updatedAt':updatedAt,
  };

  factory WalletCard.fromMap(Map<String, Object?> m) => WalletCard(
    id:m['id'] as String,title:m['title'] as String,category:m['category'] as String,
    holderName:(m['holderName'] as String?) ?? '',idNumber:(m['idNumber'] as String?) ?? '',
    issueDate:(m['issueDate'] as String?) ?? '',expiryDate:(m['expiryDate'] as String?) ?? '',
    notes:(m['notes'] as String?) ?? '',frontPath:m['frontPath'] as String?,
    backPath:m['backPath'] as String?,frontDriveFileId:m['frontDriveFileId'] as String?,
    backDriveFileId:m['backDriveFileId'] as String?,favorite:(m['favorite'] as int? ?? 0) == 1,
    createdAt:m['createdAt'] as String,updatedAt:m['updatedAt'] as String,
  );

  List<Object?> toSheetRow() => [
    id,title,category,holderName,idNumber,issueDate,expiryDate,notes,
    frontDriveFileId ?? '',backDriveFileId ?? '',favorite,createdAt,updatedAt,
  ];
}
