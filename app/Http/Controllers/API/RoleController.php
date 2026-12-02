<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

use App\Models\Role;
use Illuminate\Support\Facades\Log;

/**
 * @OA\Tag(
 *     name="Roles",
 *     description="Endpoints para la gestión de roles de usuario"
 * )
 */
class RoleController extends Controller
{
    /**
     * @OA\Get(
     *     path="/api/roles",
     *     summary="Listar todos los roles",
     *     tags={"Roles"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Response(
     *         response=200,
     *         description="Listado de roles obtenido correctamente",
     *         @OA\JsonContent(type="array",
     *             @OA\Items(
     *                 @OA\Property(property="id", type="integer", example=1),
     *                 @OA\Property(property="name", type="string", example="Administrador")
     *             )
     *         )
     *     ),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function index()
    {
        try {
            $roles = Role::all();

            Log::info('Listado de roles obtenido', [
                'total' => $roles->count(),
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json($roles, 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener roles', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Ocurrió un error al obtener los roles.'], 500);
        }
    }

    /**
     * @OA\Post(
     *     path="/api/roles",
     *     summary="Crear un nuevo rol",
     *     tags={"Roles"},
     *     security={{"bearerAuth":{}}},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\JsonContent(
     *             required={"name"},
     *             @OA\Property(property="name", type="string", example="Supervisor"),
     *             @OA\Property(property="description", type="string", example="Descripción Supervisor")
     *         )
     *     ),
     *     @OA\Response(response=201, description="Rol creado correctamente"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function store(Request $request)
    {
        try {
            $validated = $request->validate([
                'name' => 'required|string|max:255|unique:roles,name',
                'description' => 'required|string|max:255',
            ]);

            $role = Role::create($validated);

            Log::info('Rol creado', [
                'role_id' => $role->id,
                'user_id' => $request->user()->id ?? null,
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json([
                'message' => 'Rol creado correctamente.',
                'data' => $role
            ], 201);
        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning('Error de validación al crear rol', ['errors' => $e->errors()]);

            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            Log::error('Error inesperado al crear rol', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Ocurrió un error al crear el rol.'], 500);
        }
    }

    /**
     * @OA\Get(
     *     path="/api/roles/{id}",
     *     summary="Obtener un rol por ID",
     *     tags={"Roles"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         @OA\Schema(type="integer"),
     *         description="ID del rol"
     *     ),
     *     @OA\Response(response=200, description="Rol encontrado"),
     *     @OA\Response(response=404, description="Rol no encontrado"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function show($id)
    {
        try {
            $role = Role::find($id);

            if (!$role) {
                Log::warning('Rol no encontrado', ['id' => $id]);
                return response()->json(['message' => 'Rol no encontrado.'], 404);
            }

            return response()->json($role, 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener rol', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Ocurrió un error al obtener el rol.'], 500);
        }
    }

    /**
     * @OA\Put(
     *     path="/api/roles/{id}",
     *     summary="Actualizar un rol existente",
     *     tags={"Roles"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         @OA\Schema(type="integer"),
     *         description="ID del rol"
     *     ),
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\JsonContent(
     *             @OA\Property(property="name", type="string", example="Editor"),
     *             @OA\Property(property="description", type="string", example="Descripción Editor")
     *         )
     *     ),
     *     @OA\Response(response=200, description="Rol actualizado correctamente"),
     *     @OA\Response(response=404, description="Rol no encontrado"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function update(Request $request, $id)
    {
        try {
            $validated = $request->validate([
                'name' => 'required|string|max:255|unique:roles,name,' . $id,
                'description' => 'nullable|string|max:500',
            ]);

            $role = Role::find($id);

            if (!$role) {
                Log::warning('Intento de actualización de rol no existente', ['id' => $id]);
                return response()->json(['message' => 'Rol no encontrado.'], 404);
            }

            $role->update($validated);

            Log::info('Rol actualizado', [
                'role_id' => $role->id,
                'user_id' => $request->user()->id ?? null,
            ]);

            return response()->json([
                'message' => 'Rol actualizado correctamente.',
                'data' => $role
            ], 200);
        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning('Error de validación al actualizar rol', ['errors' => $e->errors()]);
            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            Log::error('Error inesperado al actualizar rol', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Ocurrió un error al actualizar el rol.'], 500);
        }
    }

    /**
     * @OA\Delete(
     *     path="/api/roles/{id}",
     *     summary="Eliminar un rol por ID",
     *     tags={"Roles"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         @OA\Schema(type="integer"),
     *         description="ID del rol"
     *     ),
     *     @OA\Response(response=200, description="Rol eliminado correctamente"),
     *     @OA\Response(response=404, description="Rol no encontrado"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function destroy($id)
    {
        try {
            $role = Role::find($id);

            if (!$role) {
                Log::warning('Intento de eliminación de rol no existente', ['id' => $id]);
                return response()->json(['message' => 'Rol no encontrado.'], 404);
            }

            $role->delete();

            Log::info('Rol eliminado', [
                'role_id' => $id,
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json(['message' => 'Rol eliminado correctamente.'], 200);
        } catch (\Exception $e) {
            Log::error('Error inesperado al eliminar rol', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Ocurrió un error al eliminar el rol.'], 500);
        }
    }
}
