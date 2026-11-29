<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;
use Throwable;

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
     *     description="Autentica al usuario con correo y contraseña y emite un token de acceso de Sanctum.",
     *     tags={"Autenticación"},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\JsonContent(
     *             required={"email","password"},
     *             @OA\Property(property="email", type="string", format="email", example="admin@example.com"),
     *             @OA\Property(property="password", type="string", format="password", example="12345678")
     *         )
     *     ),
     *     @OA\Response(
     *         response=200,
     *         description="Inicio de sesión exitoso",
     *         @OA\JsonContent(
     *             @OA\Property(
     *                 property="user",
     *                 type="object",
     *                 @OA\Property(property="id", type="integer", example=1),
     *                 @OA\Property(property="name", type="string", example="Administrador"),
     *                 @OA\Property(property="email", type="string", example="admin@example.com"),
     *                 @OA\Property(property="role", type="string", example="admin")
     *             ),
     *             @OA\Property(property="token", type="string", example="1|uk31sdf82j91KDJAS8sd91...")
     *         )
     *     ),
     *     @OA\Response(
     *         response=401,
     *         description="Credenciales incorrectas"
     *     ),
     *     @OA\Response(
     *         response=500,
     *         description="Error interno del servidor"
     *     )
     * )
     */
    public function login(Request $request)
    {
        try {
            // Validar que se envíen el correo con formato válido y la contraseña
            $credentials = $request->validate([
                'email' => 'required|email',
                'password' => 'required|string',
            ]);

            // Intentar autenticar al usuario con las credenciales recibidas
            if (!Auth::attempt($credentials)) {
                Log::warning('Intento de inicio de sesión fallido.', [
                    'email' => $credentials['email'],
                    'ip' => $request->ip(),
                ]);

                return response()->json(['message' => 'Credenciales incorrectas.'], 401);
            }

            /** @var \App\Models\User $user */
            $user = Auth::user();

            // Generar token personal de Sanctum para consumir endpoints protegidos
            $token = $user->createToken('API Token')->plainTextToken;

            return response()->json([
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'email' => $user->email,
                    'role' => $user->role->name ?? null,
                ],
                'token' => $token,
            ], 200);
        } catch (ValidationException $e) {
            // Re-lanzar errores de validación para que Laravel responda 422
            throw $e;
        } catch (Throwable $e) {
            // Registrar detalles del error en los logs sin exponer datos sensibles al cliente
            Log::error('Error inesperado al iniciar sesión.', [
                'email' => $request->input('email'),
                'ip' => $request->ip(),
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
            ]);

            return response()->json([
                'message' => 'Error interno del servidor al iniciar sesión.',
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
     *     ),
     *     @OA\Response(
     *         response=401,
     *         description="No autenticado"
     *     )
     * )
     */
    public function logout(Request $request)
    {
        try {
            $request->user()?->currentAccessToken()?->delete();

            return response()->json(['message' => 'Sesión cerrada correctamente.'], 200);
        } catch (Throwable $e) {
            Log::error('Error inesperado al cerrar sesión.', [
                'user_id' => $request->user()?->id,
                'ip' => $request->ip(),
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
            ]);

            return response()->json([
                'message' => 'Error interno del servidor al cerrar sesión.',
            ], 500);
        }
    }
}