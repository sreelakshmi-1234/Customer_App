// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'userData_reponse.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserDataAdapter extends TypeAdapter<UserData> {
  @override
  final int typeId = 0;

  @override
  UserData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserData(
      relationStatus: fields[0] as bool?,
      authToken: fields[1] as String?,
      role: fields[2] as String?,
      roleId: fields[3] as int?,
      mainPatientId: fields[4] as int?,
      loginStatus: fields[5] as int?,
      id: fields[6] as int?,
      fullName: fields[7] as String?,
      email: fields[8] as String?,
      dob: fields[9] as String?,
      gender: fields[10] as String?,
      phoneNumber: fields[11] as String?,
      relation: fields[12] as String?,
      alternatePhoneNumber: fields[13] as String?,
      alternatePhoneNumberCountryCode: fields[14] as String?,
      occupation: fields[15] as String?,
      originCountry: fields[16] as String?,
      country: fields[17] as String?,
      state: fields[18] as String?,
      address: fields[19] as String?,
      permanentAddress: fields[20] as String?,
      profile: fields[21] as String?,
      bio: fields[22] as String?,
      status: fields[23] as int?,
      deleteStatus: fields[24] as int?,
      isNri: fields[25] as int?,
      bloodGroup: fields[26] as String?,
      createdAt: fields[27] as String?,
      updatedAt: fields[28] as String?,
      age: fields[29] as int?,
      medicalHistory: (fields[30] as List?)?.cast<MedicalHistory>(),
    );
  }

  @override
  void write(BinaryWriter writer, UserData obj) {
    writer
      ..writeByte(31)
      ..writeByte(0)
      ..write(obj.relationStatus)
      ..writeByte(1)
      ..write(obj.authToken)
      ..writeByte(2)
      ..write(obj.role)
      ..writeByte(3)
      ..write(obj.roleId)
      ..writeByte(4)
      ..write(obj.mainPatientId)
      ..writeByte(5)
      ..write(obj.loginStatus)
      ..writeByte(6)
      ..write(obj.id)
      ..writeByte(7)
      ..write(obj.fullName)
      ..writeByte(8)
      ..write(obj.email)
      ..writeByte(9)
      ..write(obj.dob)
      ..writeByte(10)
      ..write(obj.gender)
      ..writeByte(11)
      ..write(obj.phoneNumber)
      ..writeByte(12)
      ..write(obj.relation)
      ..writeByte(13)
      ..write(obj.alternatePhoneNumber)
      ..writeByte(14)
      ..write(obj.alternatePhoneNumberCountryCode)
      ..writeByte(15)
      ..write(obj.occupation)
      ..writeByte(16)
      ..write(obj.originCountry)
      ..writeByte(17)
      ..write(obj.country)
      ..writeByte(18)
      ..write(obj.state)
      ..writeByte(19)
      ..write(obj.address)
      ..writeByte(20)
      ..write(obj.permanentAddress)
      ..writeByte(21)
      ..write(obj.profile)
      ..writeByte(22)
      ..write(obj.bio)
      ..writeByte(23)
      ..write(obj.status)
      ..writeByte(24)
      ..write(obj.deleteStatus)
      ..writeByte(25)
      ..write(obj.isNri)
      ..writeByte(26)
      ..write(obj.bloodGroup)
      ..writeByte(27)
      ..write(obj.createdAt)
      ..writeByte(28)
      ..write(obj.updatedAt)
      ..writeByte(29)
      ..write(obj.age)
      ..writeByte(30)
      ..write(obj.medicalHistory);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
