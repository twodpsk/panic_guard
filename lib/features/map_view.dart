import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  GoogleMapController? _mapController;
  LatLng _currentPosition = const LatLng(37.5665, 126.9780);
  bool _showHospitalList = false;
  String? _selectedHospitalName;

  // 현재 위치 주소 표시용
  String? _currentAddress;

  final List<_Hospital> _hospitals = [
    _Hospital(
        name: "강동경희대병원 정신건강의학과",
        address: "서울 강동구 동남로 892",
        position: const LatLng(37.5477, 127.1580)),
    _Hospital(
        name: "대성정신건강의학과의원",
        address: "서울 강동구 구천면로 376",
        position: const LatLng(37.5290, 127.1290)),
    _Hospital(
        name: "연세강신경과정신과의원",
        address: "서울 강동구 천호대로 1027",
        position: const LatLng(37.5405, 127.1235)),
    _Hospital(
        name: "나우정신건강의학과의원 (소아청소년)",
        address: "서울 강동구 천호동",
        position: const LatLng(37.5380, 127.1230)),
    _Hospital(
        name: "맑은샘 정신건강의학과의원",
        address: "서울 강동구 양재대로 1655",
        position: const LatLng(37.5360, 127.1330)),
  ];

  final CameraPosition _initialPosition =
  const CameraPosition(target: LatLng(37.5665, 126.9780), zoom: 12);

  Future<void> _determinePosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) return;
      }

      Position position =
      await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.low);

      // 좌표 -> 주소 변환
      List<Placemark> placemarks =
      await placemarkFromCoordinates(position.latitude, position.longitude);
      String address = placemarks.isNotEmpty
          ? "${placemarks.first.administrativeArea ?? ''} ${placemarks.first.subAdministrativeArea ?? ''} ${placemarks.first.thoroughfare ?? ''} ${placemarks.first.subThoroughfare ?? ''}"
          : "주소를 가져올 수 없음";

      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _currentAddress = address;
      });

      _mapController?.animateCamera(CameraUpdate.newLatLngZoom(_currentPosition, 14));
    } catch (e) {
      setState(() {
        _currentAddress = "주소를 가져올 수 없음";
      });
    }
  }

  double _distance(LatLng a, LatLng b) =>
      Geolocator.distanceBetween(a.latitude, a.longitude, b.latitude, b.longitude);

  List<_Hospital> _sortedHospitalsByDistance() {
    final copy = List<_Hospital>.from(_hospitals);
    copy.sort((a, b) =>
        _distance(_currentPosition, a.position).compareTo(_distance(_currentPosition, b.position)));
    return copy;
  }

  Set<Marker> _createMarkers() {
    return _hospitals.map((h) {
      final isSelected = h.name == _selectedHospitalName;
      return Marker(
        markerId: MarkerId(h.name),
        position: h.position,
        infoWindow: InfoWindow(title: h.name, snippet: h.address),
        icon: BitmapDescriptor.defaultMarkerWithHue(
            isSelected ? BitmapDescriptor.hueAzure : BitmapDescriptor.hueRed),
      );
    }).toSet();
  }

  Future<void> _onSelectHospital(_Hospital h) async {
    setState(() {
      _selectedHospitalName = h.name;
      _showHospitalList = true;
    });
    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(h.position, 15));
  }

  @override
  Widget build(BuildContext context) {
    final sortedHospitals = _sortedHospitalsByDistance();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 150,
          child: GoogleMap(
            initialCameraPosition: _initialPosition,
            onMapCreated: (controller) => _mapController = controller,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapType: MapType.normal,
            markers: _createMarkers(),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _menuButton(
                  icon: Icons.my_location, text: "현재 위치", onTap: _determinePosition),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _menuButton(
                icon: Icons.local_hospital,
                text: "주변 병원 보기",
                onTap: () => setState(() => _showHospitalList = !_showHospitalList),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // 현재 위치 주소 표시
        if (_currentAddress != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              "현재 위치: $_currentAddress",
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
        if (_showHospitalList)
          SizedBox(
            height: 140,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: sortedHospitals.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final h = sortedHospitals[index];
                final distMeters = _distance(_currentPosition, h.position);
                final distText =
                distMeters >= 1000 ? "${(distMeters / 1000).toStringAsFixed(1)}km" : "${distMeters.toStringAsFixed(0)}m";
                final isSelected = h.name == _selectedHospitalName;

                return GestureDetector(
                  onTap: () => _onSelectHospital(h),
                  child: Container(
                    width: 260,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF7B68EE) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                            // ignore: deprecated_member_use
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 6,
                            offset: const Offset(0, 2))
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(h.name,
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isSelected ? Colors.white : Colors.black87),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 6),
                        Text(h.address,
                            style: TextStyle(
                                fontSize: 12,
                                color: isSelected ? Colors.white70 : Colors.black54),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        const Spacer(),
                        Text(distText,
                            style: TextStyle(
                                fontSize: 12,
                                color: isSelected ? Colors.white : Colors.black54)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _menuButton(
      {required IconData icon, required String text, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          // ignore: deprecated_member_use
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: const Color(0xFF7B68EE)),
            const SizedBox(width: 8),
            Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _Hospital {
  final String name;
  final String address;
  final LatLng position;

  _Hospital({required this.name, required this.address, required this.position});
}
