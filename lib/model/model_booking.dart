class ModelBooking {
  int? id;
  String passengerName;
  String vehicleType;
  String origin;
  String destination;
  String travelDate;
  String seats;
  int price;
  String createdAt;
  String ticketClass;

// constructor
  ModelBooking(
      {this.id,
      required this.passengerName,
      required this.vehicleType,
      required this.origin,
      required this.destination,
      required this.travelDate,
      required this.seats,
      required this.price,
      required this.createdAt,
      required this.ticketClass});

  // ✅ Getter untuk mengubah string seats "A1,B2" menjadi List<String> ["A1","B2"]
  List<String> get seatList {
    return seats.split(',').where((s) => s.isNotEmpty).toList();
  }

  // proses ubah ke tipe data Map sebelum dikirim ke SQLite
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'passengerName': passengerName,
      'vehicleType': vehicleType,
      'origin': origin,
      'destination': destination,
      'travelDate': travelDate,
      'seats': seats,
      'price': price,
      'createdAt': createdAt,
      'ticketClass': ticketClass,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  // saat db query hasilnya list of maps. kode dibawah ubah data tipe data map ke objek modelbooking.
  factory ModelBooking.fromMap(Map<String, dynamic> map) {
    return ModelBooking(
      id: map['id'] as int?,
      passengerName: map['passengerName'] as String,
      vehicleType: map['vehicleType'] as String,
      origin: map['origin'] as String,
      destination: map['destination'] as String,
      travelDate: map['travelDate'] as String,
      seats: map['seats'] as String,
      price: map['price'] as int,
      createdAt: map['createdAt'] as String,
      ticketClass: map['ticketClass'] as String,
    );
  }
}
