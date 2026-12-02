<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

use App\Models\User;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Hash;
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
            Log::error('Error al obtener usuarios', [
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
     *                 @OA\Property(property="photo", type="file")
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
            // 🔹 Validación
            $validated = $request->validate([
                'name' => 'required|string|max:255',
                'email' => 'required|email|unique:users,email',
                'password' => 'required|string|min:6',
                'phone' => 'nullable|string|max:50',
                'address' => 'nullable|string|max:255',
                'role_id' => 'required|integer|exists:roles,id',
                'photo' => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
            ]);

            // 🔹 Procesar foto si existe
            if ($request->hasFile('photo')) {
                $path = $request->file('photo')->store('users', 'public');
                $validated['photo'] = 'storage/' . $path;
            }

            // 🔹 Encriptar contraseña
            $validated['password'] = Hash::make($validated['password']);

            // 🔹 Crear usuario
            $user = User::create($validated);

            Log::info('Usuario creado correctamente', [
                'user_id' => $user->id,
                'created_by' => $request->user()->id ?? null,
            ]);

            return response()->json([
                'message' => 'Usuario creado correctamente.',
                'data' => $user
            ], 201);
        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning('Error de validación al crear usuario', ['errors' => $e->errors()]);
            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors()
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
     * @OA\Post(
     *     path="/api/users/update",
     *     summary="Actualizar usuario existente (multipart/form-data)",
     *     description="Permite actualizar un usuario, incluyendo su foto, pasando el ID dentro del formulario. Si no se envía una foto nueva, se mantiene la anterior.",
     *     tags={"Usuarios"},
     *     security={{"bearerAuth":{}}},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\MediaType(
     *             mediaType="multipart/form-data",
     *             @OA\Schema(
     *                 required={"id"},
     *                 @OA\Property(property="id", type="integer", example=9),
     *                 @OA\Property(property="name", type="string", example="Juan Pérez"),
     *                 @OA\Property(property="email", type="string", example="juan@example.com"),
     *                 @OA\Property(property="password", type="string", example="12345678"),
     *                 @OA\Property(property="phone", type="string", example="+51987654321"),
     *                 @OA\Property(property="address", type="string", example="Av. Lima 345"),
     *                 @OA\Property(property="role_id", type="integer", example=2),
     *                 @OA\Property(property="photo", type="string", format="binary", description="Foto del usuario (jpg, jpeg, png)")
     *             )
     *         )
     *     ),
     *     @OA\Response(response=200, description="Usuario actualizado correctamente"),
     *     @OA\Response(response=404, description="Usuario no encontrado"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function update(Request $request)
    {
        try {
            // ✅ Validar los datos
            $validated = $request->validate([
                'id' => 'required|integer|exists:users,id',
                'name' => 'nullable|string|max:255',
                'email' => 'nullable|email|unique:users,email,' . $request->id,
                'password' => 'nullable|string|min:6',
                'phone' => 'nullable|string|max:50',
                'address' => 'nullable|string|max:255',
                'role_id' => 'nullable|integer|exists:roles,id',
                // No validamos "photo" como image si está vacío
            ]);

            // 🔍 Buscar usuario
            $user = User::find($request->id);
            if (!$user) {
                Log::warning('Usuario no encontrado', ['id' => $request->id]);
                return response()->json(['message' => 'Usuario no encontrado.'], 404);
            }

            // 📸 Procesar foto solo si realmente se envió un archivo válido
            if ($request->hasFile('photo') && $request->file('photo')->isValid()) {
                // Eliminar la anterior si existe
                if ($user->photo && Storage::disk('public')->exists(str_replace('storage/', '', $user->photo))) {
                    Storage::disk('public')->delete(str_replace('storage/', '', $user->photo));
                }

                $path = $request->file('photo')->store('users', 'public');
                $validated['photo'] = 'storage/' . $path;
            } else {
                // Mantener la foto anterior
                $validated['photo'] = $user->photo;
            }

            // 🔐 Encriptar contraseña si se envía una nueva
            if (!empty($validated['password'])) {
                $validated['password'] = Hash::make($validated['password']);
            } else {
                unset($validated['password']);
            }

            // 🧩 Actualizar los campos válidos
            $user->fill($validated);
            $user->save();

            Log::info('Usuario actualizado correctamente', [
                'user_id' => $user->id,
                'updated_fields' => $validated,
                'updated_by' => $request->user()->id ?? null,
            ]);

            return response()->json([
                'message' => 'Usuario actualizado correctamente.',
                'data' => $user->fresh('role')
            ], 200);

        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning('Error de validación al actualizar usuario', ['errors' => $e->errors()]);
            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors()
            ], 422);

        } catch (\Exception $e) {
            Log::error('Error inesperado al actualizar usuario', [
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
     *     description="Elimina un usuario existente del sistema usando su ID. También elimina su foto de perfil si existe.",
     *     tags={"Usuarios"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         description="ID del usuario a eliminar",
     *         @OA\Schema(type="integer", example=9)
     *     ),
     *     @OA\Response(
     *         response=200,
     *         description="Usuario eliminado correctamente",
     *         @OA\JsonContent(
     *             @OA\Property(property="message", type="string", example="Usuario eliminado correctamente.")
     *         )
     *     ),
     *     @OA\Response(
     *         response=404,
     *         description="Usuario no encontrado",
     *         @OA\JsonContent(
     *             @OA\Property(property="message", type="string", example="Usuario no encontrado.")
     *         )
     *     ),
     *     @OA\Response(
     *         response=500,
     *         description="Error interno del servidor",
     *         @OA\JsonContent(
     *             @OA\Property(property="message", type="string", example="Error al eliminar el usuario.")
     *         )
     *     )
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

            // 📸 Eliminar foto si existe
            if ($user->photo && Storage::disk('public')->exists(str_replace('storage/', '', $user->photo))) {
                Storage::disk('public')->delete(str_replace('storage/', '', $user->photo));
            }

            // 🗑️ Eliminar el usuario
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
