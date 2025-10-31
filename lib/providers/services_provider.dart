import 'package:flutter_riverpod/flutter_riverpod.dart';

class Service {
  final String id;
  final String name;
  final String category;
  final double price;
  final int durationMinutes;
  final double rating;
  final int ordersCount;
  final String imageUrl;

  Service({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.durationMinutes,
    required this.rating,
    required this.ordersCount,
    required this.imageUrl,
  });

  Service copyWith({
    String? id,
    String? name,
    String? category,
    double? price,
    int? durationMinutes,
    double? rating,
    int? ordersCount,
    String? imageUrl,
  }) {
    return Service(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      rating: rating ?? this.rating,
      ordersCount: ordersCount ?? this.ordersCount,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

/// StateNotifier to manage services state
class ServicesNotifier extends StateNotifier<List<Service>> {
  ServicesNotifier() : super(_initialServices);

  static final List<Service> _initialServices = [
    Service(
      id: '1',
      name: 'Home Cleaning',
      category: 'Cleaning Services',
      price: 499,
      durationMinutes: 60,
      rating: 4.0,
      ordersCount: 21,
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/hancod-task.firebasestorage.app/o/services_images%2FChatGPT%20Image%20Oct%2030%2C%202025%2C%2003_18_11%20AM.png?alt=media&token=acd66756-7481-4eaa-89af-2ac87d790838',
    ),
    Service(
      id: '2',
      name: 'Carpet Cleaning',
      category: 'Cleaning Services',
      price: 999,
      durationMinutes: 90,
      rating: 4.0,
      ordersCount: 30,
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/hancod-task.firebasestorage.app/o/services_images%2F360_F_218970417_HqekNsoEJHkbN14V89RKagpY4sY2V6dd.jpg?alt=media&token=6a981ff0-3d6d-473f-9980-c67be7477919',
    ),
    Service(
      id: '3',
      name: 'Sofa Cleaning',
      category: 'Cleaning Services',
      price: 599,
      durationMinutes: 30,
      rating: 4.2,
      ordersCount: 30,
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/hancod-task.firebasestorage.app/o/services_images%2F360_F_414981083_oveOotQkN61xvyfx7bWuxIp7wL1FEoKs.jpg?alt=media&token=ea452993-d06e-4c85-9357-72b568c7bee7',
    ),
    Service(
      id: '4',
      name: 'Bathroom Cleaning',
      category: 'Cleaning Services',
      price: 399,
      durationMinutes: 20,
      rating: 4.8,
      ordersCount: 40,
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/hancod-task.firebasestorage.app/o/services_images%2Fbath.JPG?alt=media&token=7176c18d-e2fa-4257-bc19-475dcd1e5fcb',
    ),
    Service(
      id: '5',
      name: 'Kitchen Deep Cleaning',
      category: 'Cleaning Services',
      price: 699,
      durationMinutes: 45,
      rating: 4.5,
      ordersCount: 25,
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/hancod-task.firebasestorage.app/o/services_images%2FChatGPT%20Image%20Oct%2030%2C%202025%2C%2003_18_11%20AM.png?alt=media&token=acd66756-7481-4eaa-89af-2ac87d790838',
    ),
    Service(
      id: '6',
      name: 'Window Cleaning',
      category: 'Cleaning Services',
      price: 299,
      durationMinutes: 25,
      rating: 4.3,
      ordersCount: 28,
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/hancod-task.firebasestorage.app/o/services_images%2FChatGPT%20Image%20Oct%2030%2C%202025%2C%2003_18_11%20AM.png?alt=media&token=acd66756-7481-4eaa-89af-2ac87d790838',
    ),
    Service(
      id: '7',
      name: 'Office Cleaning',
      category: 'Cleaning Services',
      price: 1299,
      durationMinutes: 120,
      rating: 4.6,
      ordersCount: 18,
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/hancod-task.firebasestorage.app/o/services_images%2FChatGPT%20Image%20Oct%2030%2C%202025%2C%2003_18_11%20AM.png?alt=media&token=acd66756-7481-4eaa-89af-2ac87d790838',
    ),
    Service(
      id: '8',
      name: 'Car Interior Cleaning',
      category: 'Cleaning Services',
      price: 799,
      durationMinutes: 50,
      rating: 4.4,
      ordersCount: 35,
      imageUrl:
          'https://firebasestorage.googleapis.com/v0/b/hancod-task.firebasestorage.app/o/services_images%2Fistockphoto-1800033825-612x612.jpg?alt=media&token=c0d5e06a-f951-49f4-a33c-f957bd6bd0c1',
    ),
  ];

  /// Update a specific service's image URL
  void updateServiceImage(String serviceId, String newImageUrl) {
    state = state.map((service) {
      if (service.id == serviceId) {
        return service.copyWith(imageUrl: newImageUrl);
      }
      return service;
    }).toList();
  }

  /// Update entire service
  void updateService(Service updatedService) {
    state = state.map((service) {
      if (service.id == updatedService.id) {
        return updatedService;
      }
      return service;
    }).toList();
  }

  /// Add new service
  void addService(Service newService) {
    state = [...state, newService];
  }

  /// Remove service
  void removeService(String serviceId) {
    state = state.where((service) => service.id != serviceId).toList();
  }

  /// Load services from API/Firebase
  Future<void> loadServicesFromApi(List<Service> services) async {
    state = services;
  }

  /// Reset to initial services
  void reset() {
    state = _initialServices;
  }
}

/// ✅ Main provider - use this in your widgets
final servicesProvider = StateNotifierProvider<ServicesNotifier, List<Service>>(
  (ref) {
    return ServicesNotifier();
  },
);
