<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;

/**
 * @OA\Tag(
 *     name="Usuarios",
 *     description="Endpoints para la gestión de usuarios del sistema"
 * )
 */
class UserController extends Controller
{
    /**
     * @OA\Get(
     *     path="/api/users",
     *     summary="Listar todos los usuarios",
     *     tags={"Usuarios"},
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
            $users = User::with('role')->get();

            Log::info('Listado de usuarios obtenido', [
                'total' => $users->count(),
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json($users, 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener los usuarios', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Error al obtener los usuarios.'], 500);
        }
    }

    /**
     * @OA\Post(
     *     path="/api/users",
     *     summary="Crear un nuevo usuario",
     *     tags={"Usuarios"},
     *     security={{"bearerAuth":{}}},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\MediaType(
     *             mediaType="multipart/form-data",
     *             @OA\Schema(
     *                 required={"name","email","password","role_id"},
     *                 @OA\Property(property="name", type="string", example="Juan Pérez"),
     *                 @OA\Property(property="email", type="string", example="juan@example.com"),
     *                 @OA\Property(property="password", type="string", example="12345678"),
     *                 @OA\Property(property="phone", type="string", example="+51987654321"),
     *                 @OA\Property(property="address", type="string", example="Av. Los Olivos 123"),
     *                 @OA\Property(property="role_id", type="integer", example=2),
     *                 @OA\Property(property="photo", type="string", format="binary")
     *             )
     *         )
     *     ),
     *     @OA\Response(response=201, description="Usuario creado correctamente"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function store(Request $request)
    {
        try {
            $validated = $request->validate([
                'name' => 'required|string|max:255',
                'email' => 'required|email|unique:users,email',
                'password' => 'required|string|min:6',
                'phone' => 'nullable|string|max:50',
                'address' => 'nullable|string|max:255',
                'role_id' => 'required|integer|exists:roles,id',
                'photo' => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
            ]);

            if ($request->hasFile('photo')) {
                $path = $request->file('photo')->store('users', 'public');
                $validated['photo'] = 'storage/' . $path;
            }

            $now = time();

            $user = User::create([
                'name' => $validated['name'],
                'email' => $validated['email'],
                'password' => Hash::make($validated['password']),
                'phone' => $validated['phone'] ?? '',
                'adress' => $validated['address'] ?? '',
                'photo' => $validated['photo'] ?? '',
                'role_id' => $validated['role_id'],
                'created_at' => $now,
                'update_at' => $now,
            ]);

            Log::info('Usuario creado correctamente', [
                'user_id' => $user->id,
                'created_by' => $request->user()?->id,
            ]);

            return response()->json([
                'message' => 'Usuario creado correctamente.',
                'data' => $user,
            ], 201);
        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning('Error de validación al crear usuario', ['errors' => $e->errors()]);

            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors(),
            ], 422);
        } catch (\Exception $e) {
            Log::error('Error inesperado al crear usuario', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Error al crear el usuario.'], 500);
        }
    }

    /**
     * @OA\Get(
     *     path="/api/users/{id}",
     *     summary="Obtener un usuario por ID",
     *     tags={"Usuarios"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(name="id", in="path", required=true, @OA\Schema(type="integer")),
     *     @OA\Response(response=200, description="Usuario encontrado"),
     *     @OA\Response(response=404, description="Usuario no encontrado"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function show($id)
    {
        try {
            $user = User::with('role')->find($id);

            if (!$user) {
                Log::warning('Usuario no encontrado', ['id' => $id]);
                return response()->json(['message' => 'Usuario no encontrado.'], 404);
            }

            return response()->json($user, 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener usuario', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Error al obtener el usuario.'], 500);
        }
    }

    /**
     * @OA\Put(
     *     path="/api/users/{id}",
     *     summary="Actualizar un usuario existente",
     *     tags={"Usuarios"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(name="id", in="path", required=true, @OA\Schema(type="integer")),
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\MediaType(
     *             mediaType="multipart/form-data",
     *             @OA\Schema(
     *                 @OA\Property(property="name", type="string", example="Juan Pérez"),
     *                 @OA\Property(property="email", type="string", example="juan@example.com"),
     *                 @OA\Property(property="password", type="string", example="12345678"),
     *                 @OA\Property(property="phone", type="string", example="+51987654321"),
     *                 @OA\Property(property="address", type="string", example="Av. Lima 345"),
     *                 @OA\Property(property="role_id", type="integer", example=2),
     *                 @OA\Property(property="photo", type="string", format="binary")
     *             )
     *         )
     *     ),
     *     @OA\Response(response=200, description="Usuario actualizado correctamente"),
     *     @OA\Response(response=404, description="Usuario no encontrado"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function update(Request $request, $id)
    {
        try {
            $validated = $request->validate([
                'name' => 'sometimes|string|max:255',
                'email' => 'sometimes|email|unique:users,email,' . $id,
                'password' => 'nullable|string|min:6',
                'phone' => 'nullable|string|max:50',
                'address' => 'nullable|string|max:255',
                'role_id' => 'sometimes|integer|exists:roles,id',
                'photo' => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
            ]);

            $user = User::find($id);

            if (!$user) {
                Log::warning('Usuario no encontrado', ['id' => $id]);
                return response()->json(['message' => 'Usuario no encontrado.'], 404);
            }

            if ($request->hasFile('photo')) {
                if ($user->photo) {
                    $oldPath = str_replace('storage/', '', $user->photo);
                    if (Storage::disk('public')->exists($oldPath)) {
                        Storage::disk('public')->delete($oldPath);
                    }
                }

                $path = $request->file('photo')->store('users', 'public');
                $validated['photo'] = 'storage/' . $path;
            }

            if (!empty($validated['password'])) {
                $validated['password'] = Hash::make($validated['password']);
            } else {
                unset($validated['password']);
            }

            if (array_key_exists('address', $validated)) {
                $validated['adress'] = $validated['address'] ?? '';
                unset($validated['address']);
            }

            if (array_key_exists('phone', $validated) && $validated['phone'] === null) {
                $validated['phone'] = '';
            }

            $validated['update_at'] = time();

            $user->update($validated);

            Log::info('Usuario actualizado correctamente', [
                'user_id' => $user->id,
                'updated_by' => $request->user()?->id,
            ]);

            return response()->json([
                'message' => 'Usuario actualizado correctamente.',
                'data' => $user->fresh('role'),
            ], 200);
        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors(),
            ], 422);
        } catch (\Exception $e) {
            Log::error('Error al actualizar usuario', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Error al actualizar el usuario.'], 500);
        }
    }

    /**
     * @OA\Delete(
     *     path="/api/users/{id}",
     *     summary="Eliminar un usuario por ID",
     *     tags={"Usuarios"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(name="id", in="path", required=true, @OA\Schema(type="integer")),
     *     @OA\Response(response=200, description="Usuario eliminado correctamente"),
     *     @OA\Response(response=404, description="Usuario no encontrado"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function destroy($id)
    {
        try {
            $user = User::find($id);

            if (!$user) {
                Log::warning('Intento de eliminación de usuario no existente', ['id' => $id]);
                return response()->json(['message' => 'Usuario no encontrado.'], 404);
            }

            if ($user->photo) {
                $oldPath = str_replace('storage/', '', $user->photo);
                if (Storage::disk('public')->exists($oldPath)) {
                    Storage::disk('public')->delete($oldPath);
                }
            }

            $user->delete();

            Log::info('Usuario eliminado correctamente', [
                'user_id' => $id,
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json(['message' => 'Usuario eliminado correctamente.'], 200);
        } catch (\Exception $e) {
            Log::error('Error inesperado al eliminar usuario', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Error al eliminar el usuario.'], 500);
        }
    }
}