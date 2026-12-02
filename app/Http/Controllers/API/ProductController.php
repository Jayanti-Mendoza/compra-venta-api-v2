<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

use App\Models\Product;
use App\Models\ProductImage;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use Picqer\Barcode\BarcodeGeneratorPNG;
use SimpleSoftwareIO\QrCode\Facades\QrCode;
use Illuminate\Support\Str;

/**
 * @OA\Tag(
 *     name="Productos",
 *     description="Endpoints para la gestión de productos del sistema"
 * )
 */
class ProductController extends Controller
{
    /**
     * @OA\Get(
     *     path="/api/products",
     *     summary="Listar todos los productos",
     *     tags={"Productos"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Response(response=200, description="Listado obtenido correctamente"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function index()
    {
        try {
            $products = Product::with(['category', 'images'])->get();

            Log::info('Listado de productos obtenido', [
                'total' => $products->count(),
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json($products, 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener productos', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error al obtener los productos.'], 500);
        }
    }

    /**
     * @OA\Post(
     *     path="/api/products",
     *     summary="Crear un nuevo producto",
     *     description="Crea un producto y genera automáticamente su código de barras y QR.",
     *     tags={"Productos"},
     *     security={{"bearerAuth":{}}},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\MediaType(
     *             mediaType="multipart/form-data",
     *             @OA\Schema(
     *                 required={"name", "price", "quantity", "category_id"},
     *                 @OA\Property(property="name", type="string", example="Laptop Gamer"),
     *                 @OA\Property(property="description", type="string", example="Laptop con procesador i7 y 16GB RAM"),
     *                 @OA\Property(property="price", type="number", format="float", example=2500.50),
     *                 @OA\Property(property="quantity", type="integer", example=5),
     *                 @OA\Property(property="category_id", type="integer", example=3),
     *                 @OA\Property(property="status", type="string", example="available"),
     *                 @OA\Property(property="fechvencimiento", type="string", format="date", example="2025-12-31"),
     *                 @OA\Property(property="images[]", type="string", format="binary", description="Imágenes del producto (pueden enviarse múltiples)")
     *             )
     *         )
     *     ),
     *     @OA\Response(response=201, description="Producto creado correctamente"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function store(Request $request)
    {
        try {
            $request->validate([
                'name' => 'required|string|max:255',
                'description' => 'nullable|string',
                'price' => 'required|numeric|min:0',
                'quantity' => 'required|integer|min:1',
                'category_id' => 'required|exists:categories,id',
                'status' => 'required|in:available,sold,archived',
                'fechvencimiento' => 'nullable|date',
                'images.*' => 'nullable|image|mimes:jpeg,png,jpg,gif|max:2048',
            ]);

            $data = $request->only([
                'name',
                'description',
                'price',
                'quantity',
                'category_id',
                'status',
                'fechvencimiento'
            ]);
            $data['user_id'] = auth()->id();

            // 🧩 Crear producto base
            $product = Product::create($data);

            // 🔹 1. Generar código de barras
            $barcodeGenerator = new BarcodeGeneratorPNG();
            $barcodeData = $barcodeGenerator->getBarcode($product->id, BarcodeGeneratorPNG::TYPE_CODE_128);
            $barcodePath = "barcodes/{$product->id}.png";
            Storage::disk('public')->put($barcodePath, $barcodeData);
            $product->barcode = $barcodePath;

            // 🔹 2. Generar código QR (en formato SVG)
            $qrCodeData = "Producto: {$product->name}\nPrecio: {$product->price}\nCantidad: {$product->quantity}\nEstado: {$product->status}";
            $qrCodeSvg = QrCode::format('svg')->size(200)->generate($qrCodeData);
            $qrCodePath = "qrcodes/{$product->id}.svg";
            Storage::disk('public')->put($qrCodePath, $qrCodeSvg);
            $product->qrcode = $qrCodePath;

            // 🔹 3. Guardar los cambios
            $product->save();

            // 🔹 4. Procesar imágenes (si existen)
            if ($request->hasFile('images')) {
                foreach ($request->file('images') as $image) {
                    $imagePath = $image->store('products', 'public');
                    ProductImage::create([
                        'product_id' => $product->id,
                        'image_path' => $imagePath,
                    ]);
                }
            }

            Log::info('Producto creado correctamente con barcode y qrcode', [
                'product_id' => $product->id,
                'barcode' => $product->barcode,
                'qrcode' => $product->qrcode,
            ]);

            return response()->json([
                'message' => 'Producto creado exitosamente.',
                'data' => $product->load('images', 'category')
            ], 201);

        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::warning('Error de validación al crear producto', ['errors' => $e->errors()]);
            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors()
            ], 422);

        } catch (\Exception $e) {
            Log::error('Error inesperado al crear producto', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error al crear el producto.'], 500);
        }
    }

    /**
     * Genera el código de barras y QR para un producto
     */
    private function generateCodes(Product $product)
    {
        try {
            // 🔢 Generar código de barras único
            $code = Str::random(10);

            // 📦 Generar barcode (PNG)
            $barcodePath = 'barcode/barcode_' . $product->id . '.png';
            $barcode = DNS1D::getBarcodePNG($code, 'C128');
            Storage::disk('public')->put($barcodePath, base64_decode($barcode));
            $product->barcode = 'storage/' . $barcodePath;

            // 🧾 Generar QR (PNG)
            $qrcodePath = 'qrcode/qrcode_' . $product->id . '.png';
            $qr = QrCode::format('png')->size(300)->generate($code);
            Storage::disk('public')->put($qrcodePath, $qr);
            $product->qrcode = 'storage/' . $qrcodePath;

            $product->save();
        } catch (\Exception $e) {
            Log::error('Error generando códigos del producto', ['message' => $e->getMessage()]);
        }
    }

    /**
     * @OA\Get(
     *     path="/api/products/{id}",
     *     summary="Obtener un producto por ID",
     *     tags={"Productos"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(name="id", in="path", required=true, @OA\Schema(type="integer")),
     *     @OA\Response(response=200, description="Producto encontrado"),
     *     @OA\Response(response=404, description="Producto no encontrado"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function show($id)
    {
        try {
            $product = Product::with(['category', 'images'])->find($id);

            if (!$product) {
                Log::warning('Producto no encontrado', ['id' => $id]);
                return response()->json(['message' => 'Producto no encontrado.'], 404);
            }

            return response()->json($product, 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener producto', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error al obtener el producto.'], 500);
        }
    }

    /**
     * @OA\Post(
     *     path="/api/products/update",
     *     summary="Actualizar un producto existente",
     *     tags={"Productos"},
     *     security={{"bearerAuth":{}}},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\MediaType(
     *             mediaType="multipart/form-data",
     *             @OA\Schema(
     *                 required={"id"},
     *                 @OA\Property(property="id", type="integer", example=5),
     *                 @OA\Property(property="name", type="string", example="Laptop Gamer Pro"),
     *                 @OA\Property(property="description", type="string", example="Versión actualizada con GPU RTX 4080"),
     *                 @OA\Property(property="price", type="number", example=2999.99),
     *                 @OA\Property(property="quantity", type="integer", example=10),
     *                 @OA\Property(property="category_id", type="integer", example=3),
     *                 @OA\Property(property="status", type="string", example="available"),
     *                 @OA\Property(property="fechvencimiento", type="string", format="date", example="2026-01-15"),
     *                 @OA\Property(property="images[]", type="string", format="binary", description="Nuevas imágenes del producto")
     *             )
     *         )
     *     ),
     *     @OA\Response(response=200, description="Producto actualizado correctamente"),
     *     @OA\Response(response=404, description="Producto no encontrado"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function update(Request $request)
    {
        try {
            $validated = $request->validate([
                'id' => 'required|integer|exists:products,id',
                'name' => 'nullable|string|max:255',
                'description' => 'nullable|string',
                'price' => 'nullable|numeric|min:0',
                'quantity' => 'nullable|integer|min:0',
                'category_id' => 'nullable|exists:categories,id',
                'status' => 'nullable|string|max:50',
                'fechvencimiento' => 'nullable|date',
                'images.*' => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
            ]);

            $product = Product::find($request->id);

            if (!$product) {
                Log::warning('Producto no encontrado', ['id' => $request->id]);
                return response()->json(['message' => 'Producto no encontrado.'], 404);
            }

            $product->fill($validated);
            $product->save();

            // 📸 Si llegan nuevas imágenes, agregarlas
            if ($request->hasFile('images')) {
                foreach ($request->file('images') as $image) {
                    $path = $image->store('products', 'public');
                    ProductImage::create([
                        'product_id' => $product->id,
                        'image_path' => 'storage/' . $path,
                    ]);
                }
            }

            Log::info('Producto actualizado correctamente', ['product_id' => $product->id]);

            return response()->json([
                'message' => 'Producto actualizado correctamente.',
                'data' => $product->load('images', 'category')
            ], 200);

        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json([
                'message' => 'Datos inválidos.',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            Log::error('Error al actualizar producto', ['message' => $e->getMessage()]);
            return response()->json(['message' => 'Error al actualizar el producto.'], 500);
        }
    }

    /**
     * @OA\Delete(
     *     path="/api/products/{id}",
     *     summary="Eliminar un producto por ID",
     *     description="Elimina un producto del sistema junto con sus imágenes, código de barras y código QR.",
     *     tags={"Productos"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         description="ID del producto a eliminar",
     *         @OA\Schema(type="integer", example=12)
     *     ),
     *     @OA\Response(
     *         response=200,
     *         description="Producto eliminado correctamente",
     *         @OA\JsonContent(
     *             @OA\Property(property="message", type="string", example="Producto eliminado correctamente.")
     *         )
     *     ),
     *     @OA\Response(
     *         response=404,
     *         description="Producto no encontrado",
     *         @OA\JsonContent(
     *             @OA\Property(property="message", type="string", example="Producto no encontrado.")
     *         )
     *     ),
     *     @OA\Response(
     *         response=500,
     *         description="Error interno del servidor",
     *         @OA\JsonContent(
     *             @OA\Property(property="message", type="string", example="Error al eliminar el producto.")
     *         )
     *     )
     * )
     */
    public function destroy($id)
    {
        try {
            $product = Product::find($id);

            if (!$product) {
                Log::warning('Intento de eliminación de producto no existente', ['id' => $id]);
                return response()->json(['message' => 'Producto no encontrado.'], 404);
            }

            // 🧹 Eliminar imágenes asociadas
            foreach ($product->images as $img) {
                if ($img->image_path && Storage::disk('public')->exists(str_replace('storage/', '', $img->image_path))) {
                    Storage::disk('public')->delete(str_replace('storage/', '', $img->image_path));
                }
                $img->delete();
            }

            // 🧾 Eliminar código de barras y QR
            foreach (['barcode', 'qrcode'] as $field) {
                if ($product->$field && Storage::disk('public')->exists(str_replace('storage/', '', $product->$field))) {
                    Storage::disk('public')->delete(str_replace('storage/', '', $product->$field));
                }
            }

            $product->delete();

            Log::info('Producto eliminado correctamente', [
                'product_id' => $id,
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json(['message' => 'Producto eliminado correctamente.'], 200);

        } catch (\Exception $e) {
            Log::error('Error inesperado al eliminar producto', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error al eliminar el producto.'], 500);
        }
    }

}
