class TouristPlace {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final double latitude;
  final double longitude;
  final double rating;
  final double distance;

  TouristPlace({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.rating,
    this.distance = 0.0,
  });
}

final List<TouristPlace> mockPlaces = [
  TouristPlace(
    id: '1',
    name: 'Machu Picchu',
    description: 'Antigua ciudad inca en los Andes de Perú.',
    imageUrl: 'https://images.unsplash.com/photo-1587595431973-160d0d94add1?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60',
    latitude: -13.1631,
    longitude: -72.5450,
    rating: 4.9,
  ),
  TouristPlace(
    id: '2',
    name: 'Torre Eiffel',
    description: 'Icónica torre de hierro en París, Francia.',
    imageUrl: 'https://images.unsplash.com/photo-1511739001486-6bfe10ce785f?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=60',
    latitude: 48.8584,
    longitude: 2.2945,
    rating: 4.7,
  ),
];
