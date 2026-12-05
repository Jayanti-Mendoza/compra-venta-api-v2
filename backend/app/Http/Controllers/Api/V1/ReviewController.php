<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\Review\ReviewRequest;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Product;
use App\Models\Review;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use OpenApi\Attributes as OA;
use Throwable;

#[OA\Tag(
    name: 'Reviews',
    description: 'Endpoints privados para crear, listar, editar y eliminar reseñas propias del usuario autenticado.'
)]
class ReviewController extends Controller
{
    /*
    |--------------------------------------------------------------------------
    | GET /api/v1/reviews/my
    |--------------------------------------------------------------------------
    |
    | Lista las reseñas creadas por el usuario autenticado.
    |
    */

    #[OA\Get(
        path: '/api/v1/reviews/my',
        summary: 'Listar mis reseñas',
        description: 'Devuelve el listado paginado de reseñas creadas por el usuario autenticado.',
        security: [['bearerAuth' => []]],
        tags: ['Reviews'],
        parameters: [
            new OA\Parameter(
                name: 'per_page',
                in: 'query',
                required: false,
                description: 'Cantidad de reseñas por página.',
                schema: new OA\Schema(type: 'integer', example: 10)
            ),
            new OA\Parameter(
                name: 'rating',
                in: 'query',
                required: false,
                description: 'Filtrar por calificación.',
                schema: new OA\Schema(type: 'integer', example: 5)
            ),
        ],
        responses: [
            new OA\Response(response: 200, description: 'Reseñas obtenidas correctamente'),
            new OA\Response(response: 401, description: 'Token Bearer faltante o inválido'),
            new OA\Response(response: 500, description: 'Error interno del servidor'),
        ]
    )]
    public function myReviews(Request $request): JsonResponse
    {
        try {
            $user = $request->user();

            $perPage = min((int) $request->get('per_page', 10), 100);
            $rating = $request->get('rating');

            $reviews = Review::query()
                ->with(['product.category', 'product.brand'])
                ->where('user_id', $user->id)
                ->when($rating, function ($query) use ($rating) {
                    $query->where('rating', $rating);
                })
                ->latest()
                ->paginate($perPage);

            return response()->json([
                'success' => true,
                'message' => 'Reseñas obtenidas correctamente.',
                'data' => [
                    'reviews' => $reviews,
                ],
            ]);
        } catch (Throwable $e) {
            Log::error('Error al listar reseñas del usuario.', [
                'user_id' => optional($request->user())->id,
                'filters' => $request->all(),
                'error_message' => $e->getMessage(),
                'error_file' => $e->getFile(),
                'error_line' => $e->getLine(),
                'trace' => $e->getTraceAsString(),
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Ocurrió un error al obtener tus reseñas.',
            ], 500);
        }
    }

    /*
    |--------------------------------------------------------------------------
    | GET /api/v1/reviews/eligible-products
    |--------------------------------------------------------------------------
    |
    | Lista productos comprados por el usuario en órdenes pagadas.
    |
    | Este endpoint será útil para que el frontend muestre qué productos
    | puede reseñar el usuario.
    |
    */

    #[OA\Get(
        path: '/api/v1/reviews/eligible-products',
        summary: 'Listar productos comprados disponibles para reseña',
        description: 'Devuelve productos comprados en órdenes pagadas, indicando si ya tienen reseña del usuario.',
        security: [['bearerAuth' => []]],
        tags: ['Reviews'],
        parameters: [
            new OA\Parameter(
                name: 'without_review',
                in: 'query',
                required: false,
                description: 'Si es 1, devuelve solo productos comprados que aún no tienen reseña.',
                schema: new OA\Schema(type: 'integer', example: 1)
            ),
            new OA\Parameter(
                name: 'per_page',
                in: 'query',
                required: false,
                description: 'Cantidad de productos por página.',
                schema: new OA\Schema(type: 'integer', example: 10)
            ),
        ],
        responses: [
            new OA\Response(response: 200, description: 'Productos obtenidos correctamente'),
            new OA\Response(response: 401, description: 'Token Bearer faltante o inválido'),
            new OA\Response(response: 500, description: 'Error interno del servidor'),
        ]
    )]
    public function eligibleProducts(Request $request): JsonResponse
    {
        try {
            $user = $request->user();
            $perPage = min((int) $request->get('per_page', 10), 100);
            $withoutReview = (int) $request->get('without_review', 0) === 1;

            /*
            |--------------------------------------------------------------------------
            | Productos comprados
            |--------------------------------------------------------------------------
            |
            | Solo consideramos productos dentro de órdenes pagadas.
            | Esto evita que el usuario reseñe productos que no compró.
            |
            */

            $purchasedProductIds = OrderItem::query()
                ->whereHas('order', function ($query) use ($user) {
                    $query->where('user_id', $user->id)
                        ->where('status', Order::STATUS_PAID);
                })
                ->pluck('product_id')
                ->unique()
                ->values();

            /*
            |--------------------------------------------------------------------------
            | Productos ya reseñados
            |--------------------------------------------------------------------------
            */

            $reviewedProductIds = Review::query()
                ->where('user_id', $user->id)
                ->pluck('product_id')
                ->unique()
                ->values();

            $productsQuery = Product::query()
                ->with(['category', 'brand'])
                ->withCount('reviews')
                ->withAvg('reviews', 'rating')
                ->whereIn('id', $purchasedProductIds);

            if ($withoutReview) {
                $productsQuery->whereNotIn('id', $reviewedProductIds);
            }

            $products = $productsQuery
                ->latest()
                ->paginate($perPage);

            /*
            |--------------------------------------------------------------------------
            | Agregar estado de reseña del usuario
            |--------------------------------------------------------------------------
            |
            | Añadimos al resultado si el producto ya fue reseñado por este usuario.
            |
            */

            $products->getCollection()->transform(function ($product) use ($user) {
                $review = Review::query()
                    ->where('user_id', $user->id)
                    ->where('product_id', $product->id)
                    ->first();

                $product->has_my_review = $review !== null;
                $product->my_review = $review;

                return $product;
            });

            return response()->json([
                'success' => true,
                'message' => 'Productos disponibles para reseña obtenidos correctamente.',
                'data' => [
                    'products' => $products,
                ],
            ]);
        } catch (Throwable $e) {
            Log::error('Error al listar productos disponibles para reseña.', [
                'user_id' => optional($request->user())->id,
                'filters' => $request->all(),
                'error_message' => $e->getMessage(),
                'error_file' => $e->getFile(),
                'error_line' => $e->getLine(),
                'trace' => $e->getTraceAsString(),
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Ocurrió un error al obtener los productos disponibles para reseña.',
            ], 500);
        }
    }

    /*
    |--------------------------------------------------------------------------
    | GET /api/v1/reviews/{id}
    |--------------------------------------------------------------------------
    |
    | Muestra una reseña propia del usuario autenticado.
    |
    */

    #[OA\Get(
        path: '/api/v1/reviews/{id}',
        summary: 'Ver mi reseña',
        description: 'Devuelve una reseña propia del usuario autenticado.',
        security: [['bearerAuth' => []]],
        tags: ['Reviews'],
        parameters: [
            new OA\Parameter(
                name: 'id',
                in: 'path',
                required: true,
                description: 'ID de la reseña.',
                schema: new OA\Schema(type: 'integer', example: 1)
            ),
        ],
        responses: [
            new OA\Response(response: 200, description: 'Reseña obtenida correctamente'),
            new OA\Response(response: 401, description: 'Token Bearer faltante o inválido'),
            new OA\Response(response: 404, description: 'Reseña no encontrada'),
            new OA\Response(response: 500, description: 'Error interno del servidor'),
        ]
    )]
    public function show(Request $request, int $id): JsonResponse
    {
        try {
            $user = $request->user();

            $review = Review::query()
                ->with(['product.category', 'product.brand'])
                ->where('user_id', $user->id)
                ->find($id);

            if (! $review) {
                return response()->json([
                    'success' => false,
                    'message' => 'Reseña no encontrada.',
                ], 404);
            }

            return response()->json([
                'success' => true,
                'message' => 'Reseña obtenida correctamente.',
                'data' => [
                    'review' => $review,
                ],
            ]);
        } catch (Throwable $e) {
            Log::error('Error al obtener reseña del usuario.', [
                'user_id' => optional($request->user())->id,
                'review_id' => $id,
                'error_message' => $e->getMessage(),
                'error_file' => $e->getFile(),
                'error_line' => $e->getLine(),
                'trace' => $e->getTraceAsString(),
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Ocurrió un error al obtener la reseña.',
            ], 500);
        }
    }

    /*
    |--------------------------------------------------------------------------
    | POST /api/v1/products/{product_id}/reviews
    |--------------------------------------------------------------------------
    |
    | Crea una reseña para un producto comprado por el usuario.
    |
    | Reglas:
    | - El producto debe existir.
    | - El usuario debe haberlo comprado en una orden paid.
    | - Solo se permite una reseña por usuario y producto.
    |
    */

    #[OA\Post(
        path: '/api/v1/products/{product_id}/reviews',
        summary: 'Crear reseña de producto comprado',
        description: 'Permite crear una reseña solo si el usuario compró el producto en una orden pagada.',
        security: [['bearerAuth' => []]],
        tags: ['Reviews'],
        parameters: [
            new OA\Parameter(
                name: 'product_id',
                in: 'path',
                required: true,
                description: 'ID del producto comprado.',
                schema: new OA\Schema(type: 'integer', example: 1)
            ),
        ],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                required: ['rating'],
                properties: [
                    new OA\Property(property: 'rating', type: 'integer', example: 5),
                    new OA\Property(property: 'comment', type: 'string', nullable: true, example: 'Excelente producto, llegó rápido y en buen estado.'),
                ]
            )
        ),
        responses: [
            new OA\Response(response: 201, description: 'Reseña creada correctamente'),
            new OA\Response(response: 401, description: 'Token Bearer faltante o inválido'),
            new OA\Response(response: 409, description: 'El usuario ya registró una reseña para este producto'),
            new OA\Response(response: 403, description: 'El usuario no compró el producto'),
            new OA\Response(response: 404, description: 'Producto no encontrado'),
            new OA\Response(response: 422, description: 'Error de validación'),
            new OA\Response(response: 500, description: 'Error interno del servidor'),
        ]
    )]
    public function store(ReviewRequest $request, int $productId): JsonResponse
    {
        try {
            $user = $request->user();

            $product = Product::query()->find($productId);

            if (! $product) {
                return response()->json([
                    'success' => false,
                    'message' => 'Producto no encontrado.',
                ], 404);
            }

            if (! $this->userPurchasedProduct($user->id, $product->id)) {
                return response()->json([
                    'success' => false,
                    'message' => 'Solo puedes reseñar productos que hayas comprado.',
                ], 403);
            }

            $existingReview = Review::query()
                ->where('user_id', $user->id)
                ->where('product_id', $product->id)
                ->first();

            if ($existingReview) {
                return response()->json([
                    'success' => false,
                    'message' => 'Ya registraste una reseña para este producto. Puedes editarla desde tus reseñas.',
                    'data' => [
                        'review' => $existingReview,
                    ],
                ], 409);
            }

            $review = DB::transaction(function () use ($request, $user, $product) {
                return Review::create([
                    'user_id' => $user->id,
                    'product_id' => $product->id,
                    'rating' => $request->rating,
                    'comment' => $request->comment,
                ])->load(['product.category', 'product.brand', 'user:id,name']);
            });

            return response()->json([
                'success' => true,
                'message' => 'Reseña creada correctamente.',
                'data' => [
                    'review' => $review,
                ],
            ], 201);
        } catch (Throwable $e) {
            Log::error('Error al crear reseña.', [
                'user_id' => optional($request->user())->id,
                'product_id' => $productId,
                'payload' => $request->validated(),
                'error_message' => $e->getMessage(),
                'error_file' => $e->getFile(),
                'error_line' => $e->getLine(),
                'trace' => $e->getTraceAsString(),
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Ocurrió un error al crear la reseña.',
            ], 500);
        }
    }

    /*
    |--------------------------------------------------------------------------
    | PUT /api/v1/reviews/{id}
    |--------------------------------------------------------------------------
    |
    | Edita una reseña propia del usuario autenticado.
    |
    */

    #[OA\Put(
        path: '/api/v1/reviews/{id}',
        summary: 'Editar reseña propia',
        description: 'Permite editar rating y comentario de una reseña creada por el usuario autenticado.',
        security: [['bearerAuth' => []]],
        tags: ['Reviews'],
        parameters: [
            new OA\Parameter(
                name: 'id',
                in: 'path',
                required: true,
                description: 'ID de la reseña.',
                schema: new OA\Schema(type: 'integer', example: 1)
            ),
        ],
        requestBody: new OA\RequestBody(
            required: true,
            content: new OA\JsonContent(
                required: ['rating'],
                properties: [
                    new OA\Property(property: 'rating', type: 'integer', example: 4),
                    new OA\Property(property: 'comment', type: 'string', nullable: true, example: 'Actualizo mi opinión después de varios días de uso.'),
                ]
            )
        ),
        responses: [
            new OA\Response(response: 200, description: 'Reseña actualizada correctamente'),
            new OA\Response(response: 401, description: 'Token Bearer faltante o inválido'),
            new OA\Response(response: 404, description: 'Reseña no encontrada'),
            new OA\Response(response: 422, description: 'Error de validación'),
            new OA\Response(response: 500, description: 'Error interno del servidor'),
        ]
    )]
    public function update(ReviewRequest $request, int $id): JsonResponse
    {
        try {
            $user = $request->user();

            $review = Review::query()
                ->where('user_id', $user->id)
                ->find($id);

            if (! $review) {
                return response()->json([
                    'success' => false,
                    'message' => 'Reseña no encontrada.',
                ], 404);
            }

            DB::transaction(function () use ($request, $review) {
                $review->update([
                    'rating' => $request->rating,
                    'comment' => $request->comment,
                ]);
            });

            return response()->json([
                'success' => true,
                'message' => 'Reseña actualizada correctamente.',
                'data' => [
                    'review' => $review->fresh(['product.category', 'product.brand', 'user:id,name']),
                ],
            ]);
        } catch (Throwable $e) {
            Log::error('Error al actualizar reseña.', [
                'user_id' => optional($request->user())->id,
                'review_id' => $id,
                'payload' => $request->validated(),
                'error_message' => $e->getMessage(),
                'error_file' => $e->getFile(),
                'error_line' => $e->getLine(),
                'trace' => $e->getTraceAsString(),
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Ocurrió un error al actualizar la reseña.',
            ], 500);
        }
    }

    /*
    |--------------------------------------------------------------------------
    | DELETE /api/v1/reviews/{id}
    |--------------------------------------------------------------------------
    |
    | Elimina una reseña propia del usuario autenticado.
    |
    */

    #[OA\Delete(
        path: '/api/v1/reviews/{id}',
        summary: 'Eliminar reseña propia',
        description: 'Permite eliminar una reseña creada por el usuario autenticado.',
        security: [['bearerAuth' => []]],
        tags: ['Reviews'],
        parameters: [
            new OA\Parameter(
                name: 'id',
                in: 'path',
                required: true,
                description: 'ID de la reseña.',
                schema: new OA\Schema(type: 'integer', example: 1)
            ),
        ],
        responses: [
            new OA\Response(response: 200, description: 'Reseña eliminada correctamente'),
            new OA\Response(response: 401, description: 'Token Bearer faltante o inválido'),
            new OA\Response(response: 404, description: 'Reseña no encontrada'),
            new OA\Response(response: 500, description: 'Error interno del servidor'),
        ]
    )]
    public function destroy(Request $request, int $id): JsonResponse
    {
        try {
            $user = $request->user();

            $review = Review::query()
                ->where('user_id', $user->id)
                ->find($id);

            if (! $review) {
                return response()->json([
                    'success' => false,
                    'message' => 'Reseña no encontrada.',
                ], 404);
            }

            DB::transaction(function () use ($review) {
                $review->delete();
            });

            return response()->json([
                'success' => true,
                'message' => 'Reseña eliminada correctamente.',
            ]);
        } catch (Throwable $e) {
            Log::error('Error al eliminar reseña.', [
                'user_id' => optional($request->user())->id,
                'review_id' => $id,
                'error_message' => $e->getMessage(),
                'error_file' => $e->getFile(),
                'error_line' => $e->getLine(),
                'trace' => $e->getTraceAsString(),
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Ocurrió un error al eliminar la reseña.',
            ], 500);
        }
    }

    /*
    |--------------------------------------------------------------------------
    | Validar si el usuario compró el producto
    |--------------------------------------------------------------------------
    |
    | Solo se consideran órdenes en estado paid.
    |
    */

    private function userPurchasedProduct(int $userId, int $productId): bool
    {
        return OrderItem::query()
            ->where('product_id', $productId)
            ->whereHas('order', function ($query) use ($userId) {
                $query->where('user_id', $userId)
                    ->where('status', Order::STATUS_PAID);
            })
            ->exists();
    }
}
