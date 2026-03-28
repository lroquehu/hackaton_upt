import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/place.dart';
import '../services/location_service.dart';
import '../services/osm_service.dart';
import '../services/favorite_service.dart';
import 'details_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late GoogleMapController mapController;
  final LocationService _locationService = LocationService();
  final OsmService _osmService = OsmService();
  final FavoriteService _favoriteService = FavoriteService();
  
  Position? _currentPosition;
  final Set<Marker> _markers = {};
  List<TouristPlace> _nearbyPlaces = [];
  bool _isLoading = true;
  String _selectedFilter = 'Turismo';
  Map<String, bool> _favoritesMap = {};

  @override
  void initState() {
    super.initState();
    _initMap();
  }

  Future<void> _initMap() async {
    try {
      final position = await _locationService.getCurrentLocation();
      if (position != null) {
        setState(() => _currentPosition = position);
        _fetchPlaces(position);
      }
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchPlaces(Position position) async {
    final places = await _osmService.getNearbyPlaces(
      position.latitude, 
      position.longitude,
      category: _selectedFilter
    );
    
    final favList = await _favoriteService.getFavorites();
    
    setState(() {
      _nearbyPlaces = places;
      _favoritesMap = {for (var id in favList) id: true};
      _markers.clear();
      for (var place in places) {
        _markers.add(
          Marker(
            markerId: MarkerId(place.id),
            position: LatLng(place.latitude, place.longitude),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              _favoritesMap.containsKey(place.id) ? BitmapDescriptor.hueRose : BitmapDescriptor.hueAzure
            ),
            onTap: () => _showPlacePreview(place),
          ),
        );
      }
    });
  }

  void _showPlacePreview(TouristPlace place) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final isFav = _favoritesMap.containsKey(place.id);
          return Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(place.imageUrl, width: 90, height: 90, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(place.name, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text('${(place.distance / 1000).toStringAsFixed(1)} km • ${place.description}', 
                            maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[600])),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: Colors.red),
                      onPressed: () async {
                        await _favoriteService.toggleFavorite(place.id);
                        final newList = await _favoriteService.getFavorites();
                        setState(() {
                          _favoritesMap = {for (var id in newList) id: true};
                        });
                        setModalState(() {});
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => DetailsScreen(place: place))),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Explorar Lugar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () {}, // Share logic
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Icon(Icons.share),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: (c) => mapController = c,
            initialCameraPosition: CameraPosition(
              target: _currentPosition != null 
                ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
                : const LatLng(-12.0464, -77.0428),
              zoom: 14,
            ),
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            padding: const EdgeInsets.only(bottom: 100),
          ),
          
          // Barra de Búsqueda Personalizada
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Colors.blueAccent),
                        const SizedBox(width: 12),
                        const Expanded(child: Text('¿A dónde quieres ir hoy?')),
                        const VerticalDivider(width: 20),
                        CircleAvatar(radius: 14, backgroundColor: Colors.blue[100], child: const Icon(Icons.person, size: 18)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Filtros rápidos estilo chip sobre el mapa
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['Turismo', 'Restaurantes', 'Museos', 'Parques'].map((filter) {
                        final isSelected = _selectedFilter == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            label: Text(filter),
                            onPressed: () {
                              setState(() => _selectedFilter = filter);
                              if (_currentPosition != null) _fetchPlaces(_currentPosition!);
                            },
                            backgroundColor: isSelected ? Colors.blueAccent : Colors.white,
                            labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
                            elevation: 2,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Botón de mi ubicación personalizado
          Positioned(
            right: 16,
            bottom: 120,
            child: FloatingActionButton(
              mini: true,
              onPressed: () {
                if (_currentPosition != null) {
                  mapController.animateCamera(CameraUpdate.newLatLngZoom(
                    LatLng(_currentPosition!.latitude, _currentPosition!.longitude), 16));
                }
              },
              backgroundColor: Colors.white,
              child: const Icon(Icons.gps_fixed, color: Colors.blueAccent),
            ),
          ),

          // Draggable Panel Estilo Premium
          DraggableScrollableSheet(
            initialChildSize: 0.12,
            minChildSize: 0.12,
            maxChildSize: 0.7,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15)],
                ),
                child: Column(
                  children: [
                    Container(margin: const EdgeInsets.symmetric(vertical: 12), width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Destinos Cercanos', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text('${_nearbyPlaces.length} encontrados', style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    const Divider(),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: _nearbyPlaces.length,
                        itemBuilder: (context, index) {
                          final place = _nearbyPlaces[index];
                          final isFav = _favoritesMap.containsKey(place.id);
                          return ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(place.imageUrl, width: 50, height: 50, fit: BoxFit.cover),
                            ),
                            title: Text(place.name, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                            subtitle: Text('${(place.distance / 1000).toStringAsFixed(1)} km • ${place.description}'),
                            trailing: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: Colors.red, size: 20),
                            onTap: () {
                              mapController.animateCamera(CameraUpdate.newLatLngZoom(LatLng(place.latitude, place.longitude), 17));
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          
          if (_isLoading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
