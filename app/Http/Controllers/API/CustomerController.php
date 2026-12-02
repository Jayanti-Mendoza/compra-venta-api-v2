<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

use App\Models\Customer;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;

/**
 * @OA\Tag(
 *     name="Clientes",
 *     description="Endpoints para la gestión de clientes del sistema"
 * )
 */
class CustomerController extends Controller
{
    /**
     * @OA\Get(
     *     path="/api/customers",
     *     summary="Listar todos los clientes",
     *     tags={"Clientes"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Response(response=200, description="Listado obtenido correctamente"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function index()
    {
        try {
            $customers = Customer::all();

            Log::info('Listado de clientes obtenido', [
                'total' => $customers->count(),
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json($customers, 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener clientes', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Error al obtener los clientes.'], 500);
        }
    }

    /**
     * @OA\Post(
     *     path="/api/customers",
     *     summary="Crear un nuevo cliente",
     *     tags={"Clientes"},
     *     security={{"bearerAuth":{}}},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\MediaType(
     *             mediaType="multipart/form-data",
     *             @OA\Schema(
     *                 required={"name"},
     *                 @OA\Property(property="ruc", type="string", example="10456789123"),
     *                 @OA\Property(property="name", type="string", example="Juan Pérez"),
     *                 @OA\Property(property="email", type="string", example="juan@example.com"),
     *                 @OA\Property(property="phone", type="string", example="+51987654321"),
     *                 @OA\Property(property="address", type="string", example="Av. Los Olivos 345"),
     *                 @OA\Property(property="status", type="string", example="active"),
     *                 @OA\Property(property="photo", type="string", format="binary", description="Foto del cliente (jpg, jpeg, png)")
     *             )
     *         )
     *     ),
     *     @OA\Response(response=201, description="Cliente creado correctamente"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function store(Request $request)
    {
        try {
            $validated = $request->validate([
                'ruc' => 'nullable|string|max:20|unique:customers,ruc',
                'name' => 'required|string|max:255',
                'email' => 'nullable|email|unique:customers,email',
                'phone' => 'nullable|string|max:50',
                'address' => 'nullable|string|max:255',
                'status' => 'nullable|string|max:50',
                'photo' => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
            ]);

            // 📸 Procesar foto si existe
            if ($request->hasFile('photo')) {
                $path = $request->file('photo')->store('customers', 'public');
                $validated['photo'] = 'storage/' . $path;
            }

            $customer = Customer::create($validated);

            Log::info('Cliente creado correctamente', [
                'customer_id' => $customer->id,
                'created_at' => now()->toDateTimeString(),
            ]);

            return response()->json([
                'message' => 'Cliente creado correctamente.',
                'data' => $customer
            ], 201);

        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning('Error de validación al crear cliente', ['errors' => $e->errors()]);
            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            Log::error('Error inesperado al crear cliente', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error al crear el cliente.'], 500);
        }
    }

    /**
     * @OA\Get(
     *     path="/api/customers/{id}",
     *     summary="Obtener un cliente por ID",
     *     tags={"Clientes"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(name="id", in="path", required=true, @OA\Schema(type="integer")),
     *     @OA\Response(response=200, description="Cliente encontrado"),
     *     @OA\Response(response=404, description="Cliente no encontrado"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function show($id)
    {
        try {
            $customer = Customer::find($id);

            if (!$customer) {
                Log::warning('Cliente no encontrado', ['id' => $id]);
                return response()->json(['message' => 'Cliente no encontrado.'], 404);
            }

            return response()->json($customer, 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener cliente', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error al obtener el cliente.'], 500);
        }
    }

    /**
     * @OA\Post(
     *     path="/api/customers/update",
     *     summary="Actualizar cliente existente (multipart/form-data)",
     *     description="Permite actualizar un cliente, incluyendo su foto. Si no se envía una nueva, se mantiene la anterior.",
     *     tags={"Clientes"},
     *     security={{"bearerAuth":{}}},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\MediaType(
     *             mediaType="multipart/form-data",
     *             @OA\Schema(
     *                 required={"id"},
     *                 @OA\Property(property="id", type="integer", example=7),
     *                 @OA\Property(property="ruc", type="string", example="10456789123"),
     *                 @OA\Property(property="name", type="string", example="Juan Pérez"),
     *                 @OA\Property(property="email", type="string", example="juan@example.com"),
     *                 @OA\Property(property="phone", type="string", example="+51987654321"),
     *                 @OA\Property(property="address", type="string", example="Av. Los Olivos 345"),
     *                 @OA\Property(property="status", type="string", example="active"),
     *                 @OA\Property(property="photo", type="string", format="binary", description="Foto del cliente (jpg, jpeg, png)")
     *             )
     *         )
     *     ),
     *     @OA\Response(response=200, description="Cliente actualizado correctamente"),
     *     @OA\Response(response=404, description="Cliente no encontrado"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function update(Request $request)
    {
        try {
            $validated = $request->validate([
                'id' => 'required|integer|exists:customers,id',
                'ruc' => 'nullable|string|max:20|unique:customers,ruc,' . $request->id,
                'name' => 'nullable|string|max:255',
                'email' => 'nullable|email|unique:customers,email,' . $request->id,
                'phone' => 'nullable|string|max:50',
                'address' => 'nullable|string|max:255',
                'status' => 'nullable|string|max:50',
            ]);

            $customer = Customer::find($request->id);

            if (!$customer) {
                Log::warning('Cliente no encontrado', ['id' => $request->id]);
                return response()->json(['message' => 'Cliente no encontrado.'], 404);
            }

            // 📸 Procesar foto solo si realmente se envió un archivo válido
            if ($request->hasFile('photo') && $request->file('photo')->isValid()) {
                if ($customer->photo && Storage::disk('public')->exists(str_replace('storage/', '', $customer->photo))) {
                    Storage::disk('public')->delete(str_replace('storage/', '', $customer->photo));
                }

                $path = $request->file('photo')->store('customers', 'public');
                $validated['photo'] = 'storage/' . $path;
            } else {
                $validated['photo'] = $customer->photo;
            }

            $customer->fill($validated);
            $customer->save();

            Log::info('Cliente actualizado correctamente', [
                'customer_id' => $customer->id,
                'updated_fields' => $validated,
            ]);

            return response()->json([
                'message' => 'Cliente actualizado correctamente.',
                'data' => $customer
            ], 200);

        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning('Error de validación al actualizar cliente', ['errors' => $e->errors()]);
            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors()
            ], 422);

        } catch (\Exception $e) {
            Log::error('Error inesperado al actualizar cliente', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error al actualizar el cliente.'], 500);
        }
    }

    /**
     * @OA\Delete(
     *     path="/api/customers/{id}",
     *     summary="Eliminar un cliente por ID",
     *     description="Elimina un cliente existente del sistema y su foto si existe.",
     *     tags={"Clientes"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         description="ID del cliente a eliminar",
     *         @OA\Schema(type="integer", example=9)
     *     ),
     *     @OA\Response(response=200, description="Cliente eliminado correctamente"),
     *     @OA\Response(response=404, description="Cliente no encontrado"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function destroy($id)
    {
        try {
            $customer = Customer::find($id);

            if (!$customer) {
                Log::warning('Intento de eliminación de cliente no existente', ['id' => $id]);
                return response()->json(['message' => 'Cliente no encontrado.'], 404);
            }

            // 📸 Eliminar foto si existe
            if ($customer->photo && Storage::disk('public')->exists(str_replace('storage/', '', $customer->photo))) {
                Storage::disk('public')->delete(str_replace('storage/', '', $customer->photo));
            }

            $customer->delete();

            Log::info('Cliente eliminado correctamente', [
                'customer_id' => $id,
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json(['message' => 'Cliente eliminado correctamente.'], 200);

        } catch (\Exception $e) {
            Log::error('Error inesperado al eliminar cliente', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error al eliminar el cliente.'], 500);
        }
    }
}
