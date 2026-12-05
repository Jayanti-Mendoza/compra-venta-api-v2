<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use OpenApi\Attributes as OA;

#[OA\Info(
    version: '1.0.0',
    title: 'Ecommerce API',
    description: 'Documentación API REST para el proyecto Ecommerce en Laravel 13'
)]
#[OA\Server(
    url: 'http://127.0.0.1:8000',
    description: 'Servidor local'
)]
class TestController extends Controller
{
    #[OA\Get(
        path: '/api/test',
        summary: 'Endpoint de prueba',
        tags: ['Test'],
        responses: [
            new OA\Response(
                response: 200,
                description: 'API funcionando correctamente',
                content: new OA\JsonContent(
                    type: 'object',
                    properties: [
                        new OA\Property(
                            property: 'success',
                            type: 'boolean',
                            example: true
                        ),
                        new OA\Property(
                            property: 'message',
                            type: 'string',
                            example: 'API Ecommerce Laravel 13 funcionando correctamente'
                        ),
                        new OA\Property(
                            property: 'database',
                            type: 'string',
                            example: 'ecommerce'
                        )
                    ]
                )
            )
        ]
    )]
    public function index(): JsonResponse
    {
        return response()->json([
            'success' => true,
            'message' => 'API Ecommerce Laravel 13 funcionando correctamente',
            'database' => 'ecommerce',
        ]);
    }

    #[OA\Get(
        path: '/api/user',
        summary: 'Obtener el usuario autenticado',
        description: 'Devuelve el usuario asociado al token Bearer de Sanctum.',
        security: [['bearerAuth' => []]],
        tags: ['Auth'],
        responses: [
            new OA\Response(
                response: 200,
                description: 'Usuario autenticado obtenido correctamente',
                content: new OA\JsonContent(type: 'object')
            ),
            new OA\Response(response: 401, description: 'Token Bearer faltante o inválido'),
        ]
    )]
    public function user(Request $request): JsonResponse
    {
        return response()->json($request->user());
    }
}
