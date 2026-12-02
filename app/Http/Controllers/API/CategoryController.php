<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

use App\Models\Category;
use Illuminate\Support\Facades\Log;

/**
 * @OA\Tag(
 *     name="Categorías",
 *     description="Endpoints para la gestión de categorías de productos"
 * )
 */
class CategoryController extends Controller
{
    /**
     * @OA\Get(
     *     path="/api/categories",
     *     summary="Listar todas las categorías",
     *     tags={"Categorías"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Response(
     *         response=200,
     *         description="Listado obtenido correctamente",
     *         @OA\JsonContent(type="array",
     *             @OA\Items(
     *                 @OA\Property(property="id", type="integer", example=1),
     *                 @OA\Property(property="name", type="string", example="Tecnología"),
     *                 @OA\Property(property="description", type="string", example="Productos tecnológicos")
     *             )
     *         )
     *     ),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function index()
    {
        try {
            $categories = Category::all();

            Log::info('Listado de categorías obtenido', [
                'total' => $categories->count(),
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json($categories, 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener categorías', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json([
                'message' => 'Ocurrió un error al obtener las categorías.'
            ], 500);
        }
    }

    /**
     * @OA\Post(
     *     path="/api/categories",
     *     summary="Crear una nueva categoría",
     *     tags={"Categorías"},
     *     security={{"bearerAuth":{}}},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\JsonContent(
     *             required={"name"},
     *             @OA\Property(property="name", type="string", example="Electrónica"),
     *             @OA\Property(property="description", type="string", example="Productos electrónicos")
     *         )
     *     ),
     *     @OA\Response(response=201, description="Categoría creada correctamente"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function store(Request $request)
    {
        try {
            $validated = $request->validate([
                'name' => 'required|string|max:255',
                'description' => 'nullable|string',
            ]);

            $category = Category::create($validated);

            Log::info('Categoría creada', [
                'category_id' => $category->id,
                'user_id' => $request->user()->id ?? null,
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json([
                'message' => 'Categoría creada correctamente.',
                'data' => $category
            ], 201);
        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning('Error de validación al crear categoría', [
                'errors' => $e->errors(),
            ]);

            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            Log::error('Error inesperado al crear categoría', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json([
                'message' => 'Ocurrió un error al crear la categoría.'
            ], 500);
        }
    }

    /**
     * @OA\Get(
     *     path="/api/categories/{id}",
     *     summary="Obtener una categoría por ID",
     *     tags={"Categorías"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         @OA\Schema(type="integer"),
     *         description="ID de la categoría"
     *     ),
     *     @OA\Response(response=200, description="Categoría encontrada"),
     *     @OA\Response(response=404, description="Categoría no encontrada"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function show($id)
    {
        try {
            $category = Category::find($id);

            if (!$category) {
                Log::warning('Categoría no encontrada', ['id' => $id]);
                return response()->json(['message' => 'Categoría no encontrada.'], 404);
            }

            return response()->json($category, 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener categoría', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json([
                'message' => 'Ocurrió un error al obtener la categoría.'
            ], 500);
        }
    }

    /**
     * @OA\Put(
     *     path="/api/categories/{id}",
     *     summary="Actualizar una categoría existente",
     *     tags={"Categorías"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         @OA\Schema(type="integer"),
     *         description="ID de la categoría"
     *     ),
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\JsonContent(
     *             @OA\Property(property="name", type="string", example="Electrodomésticos"),
     *             @OA\Property(property="description", type="string", example="Productos para el hogar")
     *         )
     *     ),
     *     @OA\Response(response=200, description="Categoría actualizada correctamente"),
     *     @OA\Response(response=404, description="Categoría no encontrada"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function update(Request $request, $id)
    {
        try {
            $validated = $request->validate([
                'name' => 'required|string|max:255',
                'description' => 'nullable|string',
            ]);

            $category = Category::find($id);

            if (!$category) {
                Log::warning('Intento de actualización de categoría no existente', ['id' => $id]);
                return response()->json(['message' => 'Categoría no encontrada.'], 404);
            }

            $category->update($validated);

            Log::info('Categoría actualizada', [
                'category_id' => $category->id,
                'user_id' => $request->user()->id ?? null,
            ]);

            return response()->json([
                'message' => 'Categoría actualizada correctamente.',
                'data' => $category
            ], 200);
        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning('Error de validación al actualizar categoría', ['errors' => $e->errors()]);
            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            Log::error('Error inesperado al actualizar categoría', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json([
                'message' => 'Ocurrió un error al actualizar la categoría.'
            ], 500);
        }
    }

    /**
     * @OA\Delete(
     *     path="/api/categories/{id}",
     *     summary="Eliminar una categoría por ID",
     *     tags={"Categorías"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         @OA\Schema(type="integer"),
     *         description="ID de la categoría"
     *     ),
     *     @OA\Response(response=200, description="Categoría eliminada correctamente"),
     *     @OA\Response(response=404, description="Categoría no encontrada"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function destroy($id)
    {
        try {
            $category = Category::find($id);

            if (!$category) {
                Log::warning('Intento de eliminación de categoría no existente', ['id' => $id]);
                return response()->json(['message' => 'Categoría no encontrada.'], 404);
            }

            $category->delete();

            Log::info('Categoría eliminada', [
                'category_id' => $id,
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json(['message' => 'Categoría eliminada correctamente.'], 200);
        } catch (\Exception $e) {
            Log::error('Error inesperado al eliminar categoría', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json([
                'message' => 'Ocurrió un error al eliminar la categoría.'
            ], 500);
        }
    }
}
