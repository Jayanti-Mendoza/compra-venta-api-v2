<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\TipoDocumento;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\Rule;

/**
 * @OA\Tag(
 *     name="Tipos de Documento",
 *     description="Endpoints para la gestión de tipos de documentos (Boleta, Factura, Nota, etc.)"
 * )
 */
class TipoDocumentoController extends Controller
{
    /**
     * @OA\Get(
     *     path="/api/tipodocumento",
     *     summary="Listar todos los tipos de documento",
     *     tags={"Tipos de Documento"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Response(
     *         response=200,
     *         description="Listado obtenido correctamente",
     *         @OA\JsonContent(
     *             type="array",
     *             @OA\Items(
     *                 @OA\Property(property="id", type="integer", example=1),
     *                 @OA\Property(property="name", type="string", example="Factura"),
     *                 @OA\Property(property="description", type="string", example="Comprobante de venta"),
     *                 @OA\Property(property="type", type="string", example="venta")
     *             )
     *         )
     *     ),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function index()
    {
        try {
            $tipos = TipoDocumento::all();

            Log::info('Listado de tipos de documento obtenido', [
                'total' => $tipos->count(),
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json($tipos, 200);
        } catch (\Throwable $e) {
            Log::error('Error al obtener tipos de documento', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Error al obtener los tipos de documento.'], 500);
        }
    }

    /**
     * @OA\Post(
     *     path="/api/tipodocumento",
     *     summary="Crear un nuevo tipo de documento",
     *     tags={"Tipos de Documento"},
     *     security={{"bearerAuth":{}}},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\JsonContent(
     *             required={"name", "type"},
     *             @OA\Property(property="name", type="string", example="Boleta"),
     *             @OA\Property(property="description", type="string", example="Documento de venta"),
     *             @OA\Property(property="type", type="string", example="venta")
     *         )
     *     ),
     *     @OA\Response(response=201, description="Tipo de documento creado correctamente"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function store(Request $request)
    {
        try {
            $validated = $request->validate([
                'name' => 'required|string|max:255|unique:tipodocumento,name',
                'description' => 'nullable|string|max:255',
                'type' => 'required|string|max:255',
            ]);

            $now = time();

            $tipo = TipoDocumento::create([
                'name' => $validated['name'],
                'description' => $validated['description'] ?? '',
                'type' => $validated['type'],
                'created_at' => $now,
                'update_at' => $now,
            ]);

            Log::info('Tipo de documento creado', [
                'tipodocumento_id' => $tipo->id,
                'user_id' => $request->user()?->id,
            ]);

            return response()->json([
                'message' => 'Tipo de documento creado correctamente.',
                'data' => $tipo,
            ], 201);
        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning('Error de validación al crear tipo de documento', ['errors' => $e->errors()]);

            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors(),
            ], 422);
        } catch (\Throwable $e) {
            Log::error('Error inesperado al crear tipo de documento', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Error al crear el tipo de documento.'], 500);
        }
    }

    /**
     * @OA\Get(
     *     path="/api/tipodocumento/{id}",
     *     summary="Obtener un tipo de documento por ID",
     *     tags={"Tipos de Documento"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         @OA\Schema(type="integer"),
     *         description="ID del tipo de documento"
     *     ),
     *     @OA\Response(response=200, description="Tipo de documento encontrado"),
     *     @OA\Response(response=404, description="Tipo de documento no encontrado"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function show($id)
    {
        try {
            $tipo = TipoDocumento::find($id);

            if (!$tipo) {
                Log::warning('Tipo de documento no encontrado', ['id' => $id]);

                return response()->json(['message' => 'Tipo de documento no encontrado.'], 404);
            }

            return response()->json($tipo, 200);
        } catch (\Throwable $e) {
            Log::error('Error al obtener tipo de documento', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Error al obtener el tipo de documento.'], 500);
        }
    }

    /**
     * @OA\Put(
     *     path="/api/tipodocumento/{id}",
     *     summary="Actualizar un tipo de documento existente",
     *     description="Permite modificar los datos de un tipo de documento existente.",
     *     tags={"Tipos de Documento"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         @OA\Schema(type="integer"),
     *         description="ID del tipo de documento"
     *     ),
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\JsonContent(
     *             required={"name", "type"},
     *             @OA\Property(property="name", type="string", example="Factura actualizada"),
     *             @OA\Property(property="description", type="string", example="Documento de venta"),
     *             @OA\Property(property="type", type="string", example="venta")
     *         )
     *     ),
     *     @OA\Response(response=200, description="Tipo de documento actualizado correctamente"),
     *     @OA\Response(response=404, description="Tipo de documento no encontrado"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function update(Request $request, $id)
    {
        try {
            $tipo = TipoDocumento::find($id);

            if (!$tipo) {
                Log::warning('Intento de actualización de tipo de documento no existente', ['id' => $id]);

                return response()->json(['message' => 'Tipo de documento no encontrado.'], 404);
            }

            $validated = $request->validate([
                'name' => [
                    'required',
                    'string',
                    'max:255',
                    Rule::unique('tipodocumento', 'name')->ignore($tipo->id),
                ],
                'description' => 'nullable|string|max:255',
                'type' => 'required|string|max:255',
            ]);

            $tipo->update([
                'name' => $validated['name'],
                'description' => $validated['description'] ?? $tipo->description,
                'type' => $validated['type'],
                'update_at' => time(),
            ]);

            Log::info('Tipo de documento actualizado', [
                'tipodocumento_id' => $tipo->id,
                'user_id' => $request->user()?->id,
            ]);

            return response()->json([
                'message' => 'Tipo de documento actualizado correctamente.',
                'data' => $tipo,
            ], 200);
        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning('Error de validación al actualizar tipo de documento', ['errors' => $e->errors()]);

            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors(),
            ], 422);
        } catch (\Throwable $e) {
            Log::error('Error inesperado al actualizar tipo de documento', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Error al actualizar el tipo de documento.'], 500);
        }
    }

    /**
     * @OA\Delete(
     *     path="/api/tipodocumento/{id}",
     *     summary="Eliminar un tipo de documento",
     *     tags={"Tipos de Documento"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         @OA\Schema(type="integer"),
     *         description="ID del tipo de documento"
     *     ),
     *     @OA\Response(response=200, description="Tipo de documento eliminado correctamente"),
     *     @OA\Response(response=404, description="Tipo de documento no encontrado"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function destroy($id)
    {
        try {
            $tipo = TipoDocumento::find($id);

            if (!$tipo) {
                Log::warning('Intento de eliminación de tipo de documento no existente', ['id' => $id]);

                return response()->json(['message' => 'Tipo de documento no encontrado.'], 404);
            }

            $tipo->delete();

            Log::info('Tipo de documento eliminado', [
                'tipodocumento_id' => $id,
            ]);

            return response()->json(['message' => 'Tipo de documento eliminado correctamente.'], 200);
        } catch (\Throwable $e) {
            Log::error('Error al eliminar tipo de documento', [
                'tipodocumento_id' => $id,
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Error al eliminar el tipo de documento.'], 500);
        }
    }
}