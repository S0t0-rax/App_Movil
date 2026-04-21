import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:movil_app/core/providers/api_providers.dart';
import 'package:movil_app/core/services/location_service.dart';
import 'package:movil_app/features/vehicles/providers/vehicle_provider.dart';
import 'package:movil_app/data/models/workshop_model.dart';
import 'package:movil_app/data/repositories/workshop_repository.dart';

class ReportEmergencyPage extends ConsumerStatefulWidget {
  const ReportEmergencyPage({super.key});

  @override
  ConsumerState<ReportEmergencyPage> createState() => _ReportEmergencyPageState();
}

class _ReportEmergencyPageState extends ConsumerState<ReportEmergencyPage> {
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  
  int? _selectedVehicleId;
  LatLng? _selectedLocation;
  final List<File> _images = [];
  NearbyWorkshop? _selectedWorkshop;
  List<NearbyWorkshop> _nearbyWorkshops = [];
  
  bool _isLoadingLocation = true;
  bool _isSubmitting = false;
  bool _isLoadingWorkshops = false;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    try {
      final pos = await LocationService.getCurrentPosition();
      setState(() {
        _selectedLocation = LatLng(pos.latitude, pos.longitude);
        _isLoadingLocation = false;
      });
      _loadNearbyWorkshops();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error de ubicación: $e')),
        );
      }
      setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _loadNearbyWorkshops() async {
    if (_selectedLocation == null) return;
    setState(() => _isLoadingWorkshops = true);
    try {
      final repo = ref.read(workshopRepositoryProvider);
      final workshops = await repo.getNearbyWorkshops(
        _selectedLocation!.latitude,
        _selectedLocation!.longitude,
      );
      setState(() => _nearbyWorkshops = workshops);
    } catch (e) {
      debugPrint('Error cargando talleres: $e');
    } finally {
      setState(() => _isLoadingWorkshops = false);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(imageSource: source, imageQuality: 70);
    if (pickedFile != null) {
      setState(() => _images.add(File(pickedFile.path)));
    }
  }

  Future<void> _submitReport() async {
    if (_selectedVehicleId == null || _selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa los campos obligatorios.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final repo = ref.read(incidentRepositoryProvider);
      final incident = await repo.reportIncident(
        carId: _selectedVehicleId!,
        lat: _selectedLocation!.latitude,
        lng: _selectedLocation!.longitude,
        description: _descriptionController.text,
        addressReference: _addressController.text,
        workshopId: _selectedWorkshop?.workshop.id,
      );

      final incidentId = incident['id'];
      
      // Subir fotos secuencialmente
      for (var img in _images) {
        await repo.uploadPhoto(incidentId, img);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Emergencia reportada con éxito!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al reportar: $e')),
        );
      }
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicleState = ref.watch(vehicleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportar Emergencia 🚨'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('1. Selecciona tu Vehículo *'),
            DropdownButtonFormField<int>(
              value: _selectedVehicleId,
              hint: const Text('Elige un vehículo'),
              items: vehicleState.vehicles.map((v) => DropdownMenuItem(
                value: v.id,
                child: Text('${v.brand} ${v.model} (${v.licensePlate})'),
              )).toList(),
              onChanged: (val) => setState(() => _selectedVehicleId = val),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),

            _buildSectionTitle('2. Ubicación del Incidente *'),
            _buildLocationPreview(),
            const SizedBox(height: 20),

            _buildSectionTitle('3. Descripción del Problema'),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Ej: Choque frontal, motor recalentado, llanta pinchada...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            _buildSectionTitle('4. Fotos del Accidente'),
            _buildImagePicker(),
            const SizedBox(height: 20),

            _buildSectionTitle('5. Seleccionar Taller (Opcional)'),
            _buildWorkshopSelector(),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitReport,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                child: _isSubmitting 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('ENVIAR REPORTE DE AUXILIO', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildLocationPreview() {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: _isLoadingLocation 
        ? const Center(child: CircularProgressIndicator())
        : Stack(
            children: [
              if (_selectedLocation != null)
                GoogleMap(
                  initialCameraPosition: CameraPosition(target: _selectedLocation!, zoom: 15),
                  markers: {Marker(markerId: const MarkerId('me'), position: _selectedLocation!)},
                  liteModeEnabled: true, // Optimizado para previsualización
                  onTap: (_) => _openMapPicker(),
                ),
              Positioned(
                bottom: 10,
                right: 10,
                child: FloatingActionButton.small(
                  onPressed: _openMapPicker,
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.edit_location_alt, color: Colors.blue),
                ),
              ),
            ],
          ),
    );
  }

  void _openMapPicker() {
    // Implementar navegación a MapPicker si se requiere ajuste manual fino
    // Por ahora simplificamos a la detección automática.
  }

  Widget _buildImagePicker() {
    return Column(
      children: [
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Cámara'),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: const Text('Galería'),
            ),
          ],
        ),
        if (_images.isNotEmpty)
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _images.length,
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.only(right: 8, top: 8),
                child: Stack(
                  children: [
                    Image.file(_images[i], width: 100, height: 100, fit: BoxFit.cover),
                    Positioned(
                      right: 0,
                      child: GestureDetector(
                        onTap: () => setState(() => _images.removeAt(i)),
                        child: const CircleAvatar(radius: 12, backgroundColor: Colors.red, child: Icon(Icons.close, size: 16, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildWorkshopSelector() {
    if (_isLoadingWorkshops) return const Center(child: CircularProgressIndicator());
    if (_nearbyWorkshops.isEmpty) return const Text('No se encontraron talleres cercanos con ubicación registrada.', style: TextStyle(color: Colors.grey));

    return Column(
      children: [
        const Text('Sugerencias cerca de ti:', style: TextStyle(fontSize: 12, color: Colors.grey)),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _nearbyWorkshops.length,
            itemBuilder: (context, i) {
              final item = _nearbyWorkshops[i];
              final isSelected = _selectedWorkshop?.workshop.id == item.workshop.id;
              return GestureDetector(
                onTap: () => setState(() => _selectedWorkshop = isSelected ? null : item),
                child: Container(
                  width: 200,
                  margin: const EdgeInsets.only(right: 10, top: 5, bottom: 5),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.blue.shade50 : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300),
                    boxShadow: isSelected ? [BoxShadow(color: Colors.blue.withOpacity(0.1), blurRadius: 4)] : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.workshop.name, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1),
                      Text(item.workshop.addressText, style: const TextStyle(fontSize: 11, color: Colors.grey), maxLines: 2),
                      const Spacer(),
                      Text('${(item.distanceMeters / 1000).toStringAsFixed(1)} km de distancia', style: const TextStyle(fontSize: 10, color: Colors.blue)),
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
}
