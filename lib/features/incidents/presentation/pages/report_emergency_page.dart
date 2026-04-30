import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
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
  double? _lat;
  double? _lng;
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
    if (mounted) {
      setState(() {
        _isLoadingLocation = true;
        _addressController.text = "Detectando dirección exacta...";
      });
    }
    try {
      final pos = await LocationService.getCurrentPosition();
      
      // Actualizar coordenadas inmediatamente para que el usuario vea progreso
      if (mounted) {
        setState(() {
          _lat = pos.latitude;
          _lng = pos.longitude;
        });
        _loadNearbyWorkshops(); // Podemos empezar a cargar talleres con las coordenadas
      }

      // Reverse geocoding (nominatim) suele tardar un poco más
      final address = await LocationService.getAddressFromLatLng(pos.latitude, pos.longitude);
      
      if (mounted) {
        setState(() {
          _addressController.text = address;
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
          _addressController.text = "";
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No pudimos obtener tu ubicación actual. Verifica que el GPS esté activo e intenta "Recalcular", o escribe la dirección manualmente.'),
            duration: Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _loadNearbyWorkshops() async {
    if (_lat == null || _lng == null) return;
    setState(() => _isLoadingWorkshops = true);
    try {
      final repo = ref.read(workshopRepositoryProvider);
      final workshops = await repo.getNearbyWorkshops(_lat!, _lng!);
      setState(() => _nearbyWorkshops = workshops);
    } catch (e) {
      debugPrint('Error cargando talleres: $e');
    } finally {
      setState(() => _isLoadingWorkshops = false);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 70);
    if (pickedFile != null) {
      setState(() => _images.add(File(pickedFile.path)));
    }
  }

  Future<void> _submitReport() async {
    if (_selectedVehicleId == null || _lat == null) {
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
        lat: _lat!,
        lng: _lng!,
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
    final vehicleState = ref.watch(vehicleStateProvider);

    return Scaffold(
      resizeToAvoidBottomInset: true, // Evita el overflow con el teclado
      appBar: AppBar(
        title: const Text('Reportar Emergencia 🚨'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          children: [
            _buildSectionTitle('1. Selecciona tu Vehículo *'),
            DropdownButtonFormField<int>(
              value: _selectedVehicleId,
              hint: const Text('Elige un vehículo'),
              items: vehicleState.cars.map((v) => DropdownMenuItem(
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
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red, 
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _isSubmitting 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('ENVIAR REPORTE DE AUXILIO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 40), // Espacio extra al final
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
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _addressController,
                readOnly: false, // Permitir edición manual por si acaso
                decoration: InputDecoration(
                  labelText: 'Ubicación del Incidente',
                  hintText: _isLoadingLocation ? 'Detectando...' : 'Escribe o verifica la dirección',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.location_on, color: Colors.red),
                  suffixIcon: _lat != null ? IconButton(
                    icon: const Icon(Icons.map, color: Colors.blue),
                    tooltip: 'Ver en Google Maps',
                    onPressed: _openExternalMap,
                  ) : null,
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 56, // Altura estándar del TextField
              child: ElevatedButton.icon(
                onPressed: _isLoadingLocation ? null : _initLocation,
                icon: const Icon(Icons.refresh, size: 20),
                label: const Text('Recalcular'),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
            ),
          ],
        ),
        if (_isLoadingLocation) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(minHeight: 2),
        ],
      ],
    );
  }

  Future<void> _openExternalMap() async {
    if (_lat == null || _lng == null) return;
    final url = 'https://www.google.com/maps/search/?api=1&query=$_lat,$_lng';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  void _openMapPicker() {
    // Ya no es necesario el picker interno complejo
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
