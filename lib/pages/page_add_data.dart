import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:belajar_lagi/model/model_booking.dart';

import '../db/db_helper.dart';
import '../tools/tools.dart';

class PageAddEdit extends StatefulWidget {
  final ModelBooking? booking;

  const PageAddEdit({super.key, this.booking});

  @override
  State<PageAddEdit> createState() => _PageAddEditState();
}

class _PageAddEditState extends State<PageAddEdit> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _originCtrl = TextEditingController();
  final TextEditingController _destinationCtrl = TextEditingController();
  final TextEditingController _dateCtrl = TextEditingController();
  final TextEditingController _priceCtrl = TextEditingController();

  int totalPrice = 0;
  String vehicleClass = 'Ekonomi';
  String vehicleType = 'Bus';
  String departureCity = "Jakarta";
  String arrivalCity = "Surabaya";
  List<String> _selectedSeats = [];
  List<String> _occupiedSeats = [];

  final Map<String, int> _classPrices = {
    'Ekonomi': 50000,
    'Bisnis': 100000,
    'Eksekutif': 150000,
  };

  final List<String> cities = [
    "Jakarta",
    "Bandung",
    "Surabaya",
    "Yogyakarta",
    "Purwokerto",
    "Madiun",
    "Bogor",
  ];

  final List<List<String?>> _seatRows = [
    ['A1', 'A2', null, 'B1', 'B2'],
    ['C1', 'C2', null, 'D1', 'D2'],
    ['E1', 'E2', null, 'F1', 'F2'],
    ['G1', 'G2', null, 'H1', 'H2'],
    ['I1', 'I2', null, 'J1', 'J2'],
  ];

  @override
  void initState() {
    super.initState();
    //widget dipakai karena booking didefinisikan di PageAddData
    if (widget.booking != null) {
      // kalau ada widget booking gada = create, sebaliknya = edit
      final b = widget.booking!;
      _nameCtrl.text = b.passengerName;
      _originCtrl.text = b.origin;
      _destinationCtrl.text = b.destination;
      _dateCtrl.text = b.travelDate;
      _priceCtrl.text = b.price.toString();
      vehicleType = b.vehicleType;
      _selectedSeats = b.seatList;
      _loadOccupiedSeats();
    }
  }

  // milih tanggal
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      _dateCtrl.text = DateFormat('dd MMM yyyy').format(picked);
      await _loadOccupiedSeats();
    }
  }

  // isi seat yg udah diambil ke occupiedseats
  Future<void> _loadOccupiedSeats() async {
    if (_dateCtrl.text.isEmpty) return;
    final seats = await DatabaseHelper.instance.getOccupiedSeats(
      vehicleType,
      _dateCtrl.text,
    );

    setState(() {
      _occupiedSeats = seats;
    });
  }

  // alert dan pilih/batal seat yg kita pilih
  void _toggleSeat(String seat) {
    if (_occupiedSeats.contains(seat)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Kursi $seat sudah terisi!')));
      return;
    }
    setState(() {
      if (_selectedSeats.contains(seat)) {
        _selectedSeats.remove(seat);
      } else {
        _selectedSeats.add(seat);
      }
    });
    _updatePrice();
  }

  // ganti harga sesuai kelas kendaraan
  void _updatePrice() {
    final pricePerSeat = _classPrices[vehicleClass] ?? 0;
    setState(() {
      totalPrice = pricePerSeat * _selectedSeats.length;
    });
  }

  // buat warna seat
  Widget _buildSeat(String? seat) {
    if (seat == null) return const SizedBox(width: 40);

    final selected = _selectedSeats.contains(seat);
    final occupied = _occupiedSeats.contains(seat);

    Color bgColor;
    if (occupied) {
      bgColor = Colors.red;
    } else if (selected) {
      bgColor = Colors.green;
    } else {
      bgColor = Colors.grey[300]!;
    }

    return GestureDetector(
      onTap: () => _toggleSeat(seat),
      child: Container(
        width: 40,
        height: 40,
        margin: const EdgeInsets.all(4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          seat,
          style: TextStyle(
            fontSize: 12,
            color: occupied || selected ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // warna keterangan seat
  Widget _seatLegend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          margin: const EdgeInsets.only(right: 6),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Text(label),
      ],
    );
  }

  // dasar UI pesan error
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // alert kalau kota sama
  void _switchCity() {
    if (departureCity == arrivalCity) {
      _showError("Kota asal dan tujuan tidak boleh sama!");
      return;
    }
    // tukar data kota
    setState(() {
      final temp = departureCity;
      departureCity = arrivalCity;
      arrivalCity = temp;
    });
  }

  Widget _buildCityDropdown(String value, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF4A90E2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: DropdownButton<String>(
        value: value,
        dropdownColor: Colors.black,
        underline: const SizedBox(),
        iconEnabledColor: Colors.white,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
        ),
        items: cities.map((String city) {
          return DropdownMenuItem<String>(
            value: city,
            child: Text(city),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Future _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSeats.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pilih kursi dulu!')));
      return;
    }

    final booking = ModelBooking(
        id: widget.booking?.id,
        passengerName: _nameCtrl.text.trim(),
        vehicleType: vehicleType,
        origin: departureCity,
        destination: arrivalCity,
        travelDate: _dateCtrl.text.trim(),
        seats: _selectedSeats.join(','), //ubah list seats ke string
        price: totalPrice,
        createdAt:
            widget.booking?.createdAt ?? DateTime.now().toIso8601String(),
        ticketClass: vehicleClass);

    if (widget.booking == null) {
      await DatabaseHelper.instance.createBooking(booking);
    } else {
      await DatabaseHelper.instance.updateBooking(booking);
    }

    Navigator.of(context).pop(true); // kembali ke pagehome.dart
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF4A90E2),
        title: const Text("Buat Pemesanan"),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameCtrl,
                cursorColor: const Color(0xFF4A90E2),
                decoration: const InputDecoration(
                  labelText: "Nama Penumpang",
                  labelStyle: TextStyle(color: Colors.black),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF4A90E2)),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.redAccent),
                  ),
                ),
                validator: (v) => v == null || v.isEmpty ? "Harus diisi" : null,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: vehicleType,
                items: const [
                  DropdownMenuItem(value: 'Bus', child: Text("Bus")),
                  DropdownMenuItem(value: 'Kereta', child: Text("Kereta")),
                ],
                onChanged: (v) {
                  setState(() => vehicleType = v ?? 'Bus');
                  _loadOccupiedSeats();
                },
                decoration: const InputDecoration(
                  labelText: "Jenis Kendargan",
                  labelStyle: TextStyle(color: Colors.black),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF4A90E2)),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.redAccent),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: vehicleClass,
                items: _classPrices.keys // key dari Map<Key, Value>
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  setState(() => vehicleClass = v ?? 'Ekonomi');
                  _updatePrice();
                },
                decoration: const InputDecoration(
                  labelText: "Kelas Kendaraan",
                  labelStyle: TextStyle(color: Colors.black),
                  enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF4A90E2))),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.redAccent),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Pilih Tujuan:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: _buildCityDropdown(departureCity, (newValue) {
                      if (newValue == arrivalCity) {
                        _showError("Kota asal dan tujuan tidak boleh sama!");
                      } else {
                        setState(() => departureCity = newValue!);
                      }
                    }),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  GestureDetector(
                    onTap: _switchCity,
                    child: const AnimatedRotation(
                      duration: Duration(milliseconds: 400),
                      turns: 0.5,
                      child: Icon(
                        Icons.compare_arrows,
                        color: Color(0xFF4A90E2),
                        size: 30,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildCityDropdown(arrivalCity, (newValue) {
                      if (newValue == departureCity) {
                        _showError("Kota asal dan tujuan tidak boleh sama!");
                      } else {
                        setState(() => arrivalCity = newValue!);
                      }
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _dateCtrl,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Tanggal",
                  labelStyle: TextStyle(color: Colors.black),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF4A90E2)),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF4A98E2)),
                  ),
                ),
                onTap: _pickDate,
                validator: (v) =>
                    v == null || v.isEmpty ? "Pilih tanggal" : null,
              ),
              const SizedBox(height: 16),
              const Text(
                "Pilih Kursi:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Column(
                children: _seatRows
                    .map(
                      (row) => Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: row.map((s) => _buildSeat(s)).toList(),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _seatLegend(Colors.green, "Dipilih"),
                  _seatLegend(Colors.red, "Terisi"),
                  _seatLegend(Colors.grey[300]!, "Kosong"),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Harga Total:",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    CurrencyFormat.convertToIdr(totalPrice),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _save,
                style: ButtonStyle(
                  foregroundColor: WidgetStateProperty.all<Color>(Colors.white),
                  backgroundColor:
                      WidgetStateProperty.all<Color>(const Color(0xFF4A90E2)),
                  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50)),
                  ),
                ),
                child: const Text("Buat Pesanan"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
