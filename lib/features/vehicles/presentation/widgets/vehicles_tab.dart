import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movil_app/data/models/car_model.dart';
import 'package:movil_app/features/vehicles/providers/vehicle_provider.dart';

class VehiclesTab extends ConsumerStatefulWidget {
  const VehiclesTab({super.key});

  @override
  ConsumerState<VehiclesTab> createState() => _VehiclesTabState();
}

class _VehiclesTabState extends ConsumerState<VehiclesTab> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(vehicleStateProvider.notifier).fetchCars());
  }

  void _showCarForm([CarModel? car]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _CarFormBottomSheet(car: car),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicleState = ref.watch(vehicleStateProvider);

    return Scaffold(
      body: vehicleState.isLoading && vehicleState.cars.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : vehicleState.error != null && vehicleState.cars.isEmpty
              ? _buildErrorState(vehicleState.error!)
              : vehicleState.cars.isEmpty
                  ? _buildEmptyState()
                  : _buildCarsList(vehicleState.cars),
      floatingActionButton: FloatingActionButton.extended(

        onPressed: () => _showCarForm(),
        backgroundColor: Colors.blueAccent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('AÑADIR VEHÍCULO', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(
              'Ocurrió un problema:',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red.shade900),
            ),
            const SizedBox(height: 8),
            Text(error, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => ref.read(vehicleStateProvider.notifier).fetchCars(),
              child: const Text('REINTENTAR'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarsList(List<CarModel> cars) {
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(vehicleStateProvider.notifier).fetchCars();
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: cars.length,
        itemBuilder: (context, index) {
          final car = cars[index];
          return _CarCard(
            car: car,
            onEdit: () => _showCarForm(car),
            onDelete: () => _confirmDelete(car),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(vehicleStateProvider.notifier).fetchCars();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.5,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.directions_car_outlined, size: 80, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              const Text(
                'No tienes vehículos registrados',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => _showCarForm(),
                child: const Text('Registrar mi primer coche'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(CarModel car) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar vehículo?'),
        content: Text('Esta acción eliminará el vehículo ${car.brand} ${car.model} con placa ${car.licensePlate}.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
          TextButton(
            onPressed: () {
              ref.read(vehicleStateProvider.notifier).deleteCar(car.id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('ELIMINAR'),
          ),
        ],
      ),
    );
  }
}

class _CarCard extends StatelessWidget {
  final CarModel car;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CarCard({required this.car, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blueAccent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.directions_car, color: Colors.blueAccent),
        ),
        title: Text(
          '${car.brand} ${car.model}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Placa: ${car.licensePlate}', style: const TextStyle(fontWeight: FontWeight.w500)),
            if (car.year != null) Text('Año: ${car.year} • Color: ${car.color ?? 'N/A'}'),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('Editar')),
            const PopupMenuItem(value: 'delete', child: Text('Eliminar')),
          ],
          onSelected: (val) {
            if (val == 'edit') onEdit();
            if (val == 'delete') onDelete();
          },
        ),
      ),
    );
  }
}

class _CarFormBottomSheet extends ConsumerStatefulWidget {
  final CarModel? car;
  const _CarFormBottomSheet({this.car});

  @override
  ConsumerState<_CarFormBottomSheet> createState() => _CarFormBottomSheetState();
}

class _CarFormBottomSheetState extends ConsumerState<_CarFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late TextEditingController _plateController;
  late TextEditingController _yearController;
  late TextEditingController _colorController;

  @override
  void initState() {
    super.initState();
    _brandController = TextEditingController(text: widget.car?.brand);
    _modelController = TextEditingController(text: widget.car?.model);
    _plateController = TextEditingController(text: widget.car?.licensePlate);
    _yearController = TextEditingController(text: widget.car?.year?.toString());
    _colorController = TextEditingController(text: widget.car?.color);
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _plateController.dispose();
    _yearController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  void _save() async {
    if (_formKey.currentState!.validate()) {
      final carData = CarModel(
        id: widget.car?.id ?? 0,
        brand: _brandController.text.trim(),
        model: _modelController.text.trim(),
        licensePlate: _plateController.text.trim().toUpperCase(),
        year: int.tryParse(_yearController.text),
        color: _colorController.text.trim(),
      );

      if (widget.car == null) {
        await ref.read(vehicleStateProvider.notifier).addCar(carData);
      } else {
        await ref.read(vehicleStateProvider.notifier).updateCar(widget.car!.id, carData);
      }

      if (mounted) {
        final state = ref.read(vehicleStateProvider);
        if (state.error == null) {
          Navigator.pop(context); // Solo cerramos si fue exitoso
        } else {
          // Mostramos el error en un snackbar para que el usuario sepa por qué no se cerró
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.error!),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }

    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(vehicleStateProvider).isLoading;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.car == null ? 'Nuevo Vehículo' : 'Editar Vehículo',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _brandController,
                      decoration: _inputDecoration('Marca', Icons.label_outline),
                      validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _modelController,
                      decoration: _inputDecoration('Modelo', Icons.directions_car),
                      validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _plateController,
                decoration: _inputDecoration('Placa', Icons.pin_outlined),
                validator: (v) => v == null || v.length < 5 ? 'Placa inválida' : null,
                enabled: widget.car == null, // La placa suele ser fija
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _yearController,
                      decoration: _inputDecoration('Año', Icons.calendar_today),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _colorController,
                      decoration: _inputDecoration('Color', Icons.palette_outlined),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(widget.car == null ? 'REGISTRAR' : 'GUARDAR CAMBIOS'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
