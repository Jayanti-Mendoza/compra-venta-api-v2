<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

use App\Models\Supplier;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;

/**
 * @OA\Tag(
 *     name="Proveedores",
 *     description="Endpoints para la gestión de proveedores del sistema"
 * )
 */
class SupplierController extends Controller
{
    /**
     * @OA\Get(
     *     path="/api/suppliers",
     *     summary="Listar todos los proveedores",
     *     tags={"Proveedores"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Response(
     *         response=200,
     *         description="Listado obtenido correctamente"
     *     ),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function index()
    {
        try {
            $suppliers = Supplier::all();

            Log::info('Listado de proveedores obtenido', [
                'total' => $suppliers->count(),
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json($suppliers, 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener proveedores', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Error al obtener los proveedores.'], 500);
        }
    }

    /**
     * @OA\Post(
     *     path="/api/suppliers",
     *     summary="Crear un nuevo proveedor",
     *     tags={"Proveedores"},
     *     security={{"bearerAuth":{}}},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\MediaType(
     *             mediaType="multipart/form-data",
     *             @OA\Schema(
     *                 required={"ruc", "name"},
     *                 @OA\Property(property="ruc", type="string", example="20123456789"),
     *                 @OA\Property(property="name", type="string", example="Proveedor S.A.C."),
     *                 @OA\Property(property="email", type="string", example="proveedor@example.com"),
     *                 @OA\Property(property="phone", type="string", example="+51987654321"),
     *                 @OA\Property(property="address", type="string", example="Av. Industrial 456"),
     *                 @OA\Property(property="status", type="string", example="active"),
     *                 @OA\Property(property="photo", type="string", format="binary", description="Foto del proveedor (jpg, jpeg, png)")
     *             )
     *         )
     *     ),
     *     @OA\Response(response=201, description="Proveedor creado correctamente"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function store(Request $request)
    {
        try {
            $validated = $request->validate([
                'ruc' => 'required|string|max:20|unique:suppliers,ruc',
                'name' => 'required|string|max:255',
                'email' => 'nullable|email|unique:suppliers,email',
                'phone' => 'nullable|string|max:50',
                'address' => 'nullable|string|max:255',
                'status' => 'nullable|string|max:50',
                'photo' => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
            ]);

            // 📸 Procesar foto si existe
            if ($request->hasFile('photo')) {
                $path = $request->file('photo')->store('suppliers', 'public');
                $validated['photo'] = 'storage/' . $path;
            }

            $supplier = Supplier::create($validated);

            Log::info('Proveedor creado correctamente', [
                'supplier_id' => $supplier->id,
                'created_at' => now()->toDateTimeString(),
            ]);

            return response()->json([
                'message' => 'Proveedor creado correctamente.',
                'data' => $supplier
            ], 201);

        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning('Error de validación al crear proveedor', ['errors' => $e->errors()]);
            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            Log::error('Error inesperado al crear proveedor', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error al crear el proveedor.'], 500);
        }
    }

    /**
     * @OA\Get(
     *     path="/api/suppliers/{id}",
     *     summary="Obtener un proveedor por ID",
     *     tags={"Proveedores"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(name="id", in="path", required=true, @OA\Schema(type="integer")),
     *     @OA\Response(response=200, description="Proveedor encontrado"),
     *     @OA\Response(response=404, description="Proveedor no encontrado"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function show($id)
    {
        try {
            $supplier = Supplier::find($id);

            if (!$supplier) {
                Log::warning('Proveedor no encontrado', ['id' => $id]);
                return response()->json(['message' => 'Proveedor no encontrado.'], 404);
            }

            return response()->json($supplier, 200);

        } catch (\Exception $e) {
            Log::error('Error al obtener proveedor', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error al obtener el proveedor.'], 500);
        }
    }

    /**
     * @OA\Post(
     *     path="/api/suppliers/update",
     *     summary="Actualizar proveedor existente (multipart/form-data)",
     *     description="Permite actualizar un proveedor, incluyendo su foto. Si no se envía una nueva, se mantiene la anterior.",
     *     tags={"Proveedores"},
     *     security={{"bearerAuth":{}}},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\MediaType(
     *             mediaType="multipart/form-data",
     *             @OA\Schema(
     *                 required={"id"},
     *                 @OA\Property(property="id", type="integer", example=5),
     *                 @OA\Property(property="ruc", type="string", example="20123456789"),
     *                 @OA\Property(property="name", type="string", example="Proveedor S.A.C."),
     *                 @OA\Property(property="email", type="string", example="proveedor@example.com"),
     *                 @OA\Property(property="phone", type="string", example="+51987654321"),
     *                 @OA\Property(property="address", type="string", example="Av. Industrial 456"),
     *                 @OA\Property(property="status", type="string", example="active"),
     *                 @OA\Property(property="photo", type="string", format="binary", description="Foto del proveedor (jpg, jpeg, png)")
     *             )
     *         )
     *     ),
     *     @OA\Response(response=200, description="Proveedor actualizado correctamente"),
     *     @OA\Response(response=404, description="Proveedor no encontrado"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function update(Request $request)
    {
        try {
            $validated = $request->validate([
                'id' => 'required|integer|exists:suppliers,id',
                'ruc' => 'nullable|string|max:20|unique:suppliers,ruc,' . $request->id,
                'name' => 'nullable|string|max:255',
                'email' => 'nullable|email|unique:suppliers,email,' . $request->id,
                'phone' => 'nullable|string|max:50',
                'address' => 'nullable|string|max:255',
                'status' => 'nullable|string|max:50',
            ]);

            $supplier = Supplier::find($request->id);

            if (!$supplier) {
                Log::warning('Proveedor no encontrado', ['id' => $request->id]);
                return response()->json(['message' => 'Proveedor no encontrado.'], 404);
            }

            // 📸 Procesar la foto solo si realmente se envió un archivo válido
            if ($request->hasFile('photo') && $request->file('photo')->isValid()) {
                if ($supplier->photo && Storage::disk('public')->exists(str_replace('storage/', '', $supplier->photo))) {
                    Storage::disk('public')->delete(str_replace('storage/', '', $supplier->photo));
                }

                $path = $request->file('photo')->store('suppliers', 'public');
                $validated['photo'] = 'storage/' . $path;
            } else {
                $validated['photo'] = $supplier->photo;
            }

            $supplier->fill($validated);
            $supplier->save();

            Log::info('Proveedor actualizado correctamente', [
                'supplier_id' => $supplier->id,
                'updated_fields' => $validated,
            ]);

            return response()->json([
                'message' => 'Proveedor actualizado correctamente.',
                'data' => $supplier
            ], 200);

        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning('Error de validación al actualizar proveedor', ['errors' => $e->errors()]);
            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors()
            ], 422);

        } catch (\Exception $e) {
            Log::error('Error inesperado al actualizar proveedor', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error al actualizar el proveedor.'], 500);
        }
    }

    /**
     * @OA\Delete(
     *     path="/api/suppliers/{id}",
     *     summary="Eliminar un proveedor por ID",
     *     description="Elimina un proveedor existente del sistema y su foto si existe.",
     *     tags={"Proveedores"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         description="ID del proveedor a eliminar",
     *         @OA\Schema(type="integer", example=9)
     *     ),
     *     @OA\Response(response=200, description="Proveedor eliminado correctamente"),
     *     @OA\Response(response=404, description="Proveedor no encontrado"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function destroy($id)
    {
        try {
            $supplier = Supplier::find($id);

            if (!$supplier) {
                Log::warning('Intento de eliminación de proveedor no existente', ['id' => $id]);
                return response()->json(['message' => 'Proveedor no encontrado.'], 404);
            }

            // 📸 Eliminar foto si existe
            if ($supplier->photo && Storage::disk('public')->exists(str_replace('storage/', '', $supplier->photo))) {
                Storage::disk('public')->delete(str_replace('storage/', '', $supplier->photo));
            }

            $supplier->delete();

            Log::info('Proveedor eliminado correctamente', [
                'supplier_id' => $id,
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json(['message' => 'Proveedor eliminado correctamente.'], 200);

        } catch (\Exception $e) {
            Log::error('Error inesperado al eliminar proveedor', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error al eliminar el proveedor.'], 500);
        }
    }
}
