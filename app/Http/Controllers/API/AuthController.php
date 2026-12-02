<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

use Illuminate\Support\Facades\Auth;
use App\Models\User;

/**
 * @OA\Info(
 *     title="Compra Venta API v2",
 *     version="1.0.0",
 *     description="API de autenticación y gestión de recursos para el sistema de compra y venta."
 * )
 *
 * @OA\Server(
 *     url=L5_SWAGGER_CONST_HOST,
 *     description="Servidor principal"
 * )
 */
class AuthController extends Controller
{
    /**
     * @OA\Post(
     *     path="/api/login",
     *     summary="Iniciar sesión de usuario",
     *     description="Permite autenticar a un usuario del sistema. Devuelve los datos básicos del usuario y un token de acceso.",
     *     tags={"Autenticación"},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\JsonContent(
     *             required={"email","password"},
     *             @OA\Property(property="email", type="string", example="prueba@example.com"),
     *             @OA\Property(property="password", type="string", example="UnaClaveSegura123!")
     *         )
     *     ),
     *     @OA\Response(
     *         response=200,
     *         description="Inicio de sesión exitoso",
     *         @OA\JsonContent(
     *             @OA\Property(property="user", type="object",
     *                 @OA\Property(property="id", type="integer", example=1),
     *                 @OA\Property(property="name", type="string", example="Administrador"),
     *                 @OA\Property(property="email", type="string", example="admin@example.com"),
     *                 @OA\Property(property="role", type="string", example="admin")
     *             ),
     *             @OA\Property(property="token", type="string", example="1|uK31sdf82j91KDJAS8sd91lkajs")
     *         )
     *     ),
     *     @OA\Response(
     *         response=401,
     *         description="Credenciales incorrectas o no autorizadas."
     *     ),
     *     @OA\Response(
     *         response=500,
     *         description="Error interno del servidor."
     *     )
     * )
     */
    public function login(Request $request)
    {
        try {
            // 📌 Validación de datos del request
            $credentials = $request->validate([
                'email' => 'required|email',
                'password' => 'required|string',
            ]);

            // 🚫 Verificamos credenciales inválidas
            if (!Auth::attempt($credentials)) {
                \Log::warning('Intento de login fallido', [
                    'email' => $request->email,
                    'ip' => $request->ip(),
                    'timestamp' => now()->toDateTimeString(),
                ]);

                return response()->json([
                    'message' => 'Credenciales incorrectas.'
                ], 401);
            }

            // ✅ Autenticación exitosa: obtenemos el usuario
            $user = Auth::user();

            // 🧠 Generamos el token para el usuario autenticado
            $token = $user->createToken('API Token')->plainTextToken;

            // 🗒️ Log de sesión exitosa
            \Log::info('Inicio de sesión exitoso', [
                'user_id' => $user->id,
                'email' => $user->email,
                'ip' => $request->ip(),
                'timestamp' => now()->toDateTimeString(),
            ]);

            // 🧾 Retornamos solo la información necesaria del usuario
            return response()->json([
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'role' => $user->role->name ?? null,
                ],
                'token' => $token
            ], 200);

        } catch (\Illuminate\Validation\ValidationException $e) {
            // ⚠️ Error de validación de datos
            \Log::error('Error de validación en login', [
                'errors' => $e->errors(),
                'ip' => $request->ip(),
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors()
            ], 422);

        } catch (\Exception $e) {
            // 💥 Cualquier otro error inesperado
            \Log::error('Error inesperado en login', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
                'ip' => $request->ip(),
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json([
                'message' => 'Ocurrió un error en el servidor. Intente nuevamente más tarde.'
            ], 500);
        }
    }

    /**
     * @OA\Post(
     *     path="/api/logout",
     *     summary="Cerrar sesión de usuario",
     *     tags={"Autenticación"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Response(
     *         response=200,
     *         description="Sesión cerrada correctamente",
     *         @OA\JsonContent(
     *             @OA\Property(property="message", type="string", example="Sesión cerrada correctamente.")
     *         )
     *     )
     * )
     */
    public function logout(Request $request)
    {
        $user = $request->user();
        $user->tokens()->delete();

        return response()->json(['message' => 'Sesión cerrada correctamente.'], 200);
    }
}
