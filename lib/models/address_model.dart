class AddressModel {
  final String id;
  final String label; // mis. Home, Office
  final String recipientName;
  final String phone;
  final String street; // nama jalan + nomor
  final String village; // desa / kelurahan
  final String rt;
  final String rw;
  final String district; // kecamatan
  final String regency; // kabupaten / kota
  final String province;
  final bool isDefault;

  const AddressModel({
    this.id = '',
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.street,
    required this.village,
    required this.rt,
    required this.rw,
    required this.district,
    required this.regency,
    required this.province,
    this.isDefault = false,
  });

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    String s(String key) => map[key]?.toString() ?? '';
    return AddressModel(
      id: s('id'),
      label: s('label'),
      recipientName: s('recipient_name'),
      phone: s('phone'),
      street: s('street'),
      village: s('village'),
      rt: s('rt'),
      rw: s('rw'),
      district: s('district'),
      regency: s('regency'),
      province: s('province'),
      isDefault: map['is_default'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
        'label': label,
        'recipient_name': recipientName,
        'phone': phone,
        'street': street,
        'village': village,
        'rt': rt,
        'rw': rw,
        'district': district,
        'regency': regency,
        'province': province,
        'is_default': isDefault,
      };

  /// Format alamat lengkap, contoh:
  /// "Jl. Pahlawan No. 11, Desa Margomulyo RT 03 RW 02, Kec. Panggungrejo,
  ///  Kab. Blitar, Prov. Jawa Timur"
  String get fullAddress {
    return '$street, Desa $village RT $rt RW $rw, Kec. $district, '
        'Kab. $regency, Prov. $province';
  }
}
