<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Log;
use Barryvdh\DomPDF\Facade\Pdf;
use SimpleSoftwareIO\QrCode\Facades\QrCode;
use App\Models\Purchase;
use App\Models\PurchaseDetail;
use App\Models\Product;
use App\Models\Inventory;
use App\Models\Transaction;
use App\Models\Supplier;

class PurchaseController extends Controller
{
    /**
     * @OA\Get(
     *     path="/api/purchases",
     *     summary="Listar compras (con filtro por rango de fechas)",
     *     description="Devuelve un listado de compras realizadas, incluyendo tipo de documento, proveedor y usuario. Si se especifican fechas, filtra entre esas fechas.",
     *     tags={"Compras"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="start_date",
     *         in="query",
     *         required=false,
     *         description="Fecha de inicio (YYYY-MM-DD)",
     *         @OA\Schema(type="string", format="date", example="2025-11-01")
     *     ),
     *     @OA\Parameter(
     *         name="end_date",
     *         in="query",
     *         required=false,
     *         description="Fecha final (YYYY-MM-DD)",
     *         @OA\Schema(type="string", format="date", example="2025-11-05")
     *     ),
     *     @OA\Response(
     *         response=200,
     *         description="Listado de compras obtenido correctamente",
     *         @OA\JsonContent(
     *             @OA\Property(property="message", type="string", example="Listado de compras obtenido correctamente."),
     *             @OA\Property(
     *                 property="data",
     *                 type="array",
     *                 @OA\Items(
     *                     type="object",
     *                     @OA\Property(property="id", type="integer", example=10),
     *                     @OA\Property(property="total_cost", type="number", example=1500.50),
     *                     @OA\Property(property="purchase_date", type="string", example="2025-11-04"),
     *                     @OA\Property(property="status", type="string", example="completed"),
     *                     @OA\Property(
     *                         property="supplier",
     *                         type="object",
     *                         @OA\Property(property="id", type="integer", example=3),
     *                         @OA\Property(property="name", type="string", example="Proveedor S.A."),
     *                         @OA\Property(property="email", type="string", example="contacto@proveedor.com")
     *                     ),
     *                     @OA\Property(
     *                         property="tipodocumento",
     *                         type="object",
     *                         @OA\Property(property="id", type="integer", example=1),
     *                         @OA\Property(property="name", type="string", example="Factura")
     *                     ),
     *                     @OA\Property(
     *                         property="user",
     *                         type="object",
     *                         @OA\Property(property="id", type="integer", example=2),
     *                         @OA\Property(property="name", type="string", example="Admin System")
     *                     )
     *                 )
     *             )
     *         )
     *     ),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function index(Request $request)
    {
        try {
            $query = Purchase::with(['supplier', 'tipodocumento', 'user'])
                ->orderBy('purchase_date', 'desc');

            if ($request->filled('start_date') && $request->filled('end_date')) {
                $query->whereBetween('purchase_date', [$request->start_date, $request->end_date]);
            }

            $purchases = $query->get();

            Log::info('Listado de compras obtenido', [
                'total' => $purchases->count(),
                'filtro' => $request->only(['start_date', 'end_date']),
                'timestamp' => now()->toDateTimeString(),
            ]);

            return response()->json([
                'message' => 'Listado de compras obtenido correctamente.',
                'data' => $purchases
            ], 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener listado de compras', ['message' => $e->getMessage()]);
            return response()->json(['message' => 'Error al obtener el listado de compras.'], 500);
        }
    }

    /**
     * @OA\Post(
     *     path="/api/purchases",
     *     summary="Registrar una nueva compra",
     *     description="Registra una compra con sus detalles, actualiza el inventario, crea una transacción y genera el PDF automáticamente.",
     *     tags={"Compras"},
     *     security={{"bearerAuth":{}}},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\JsonContent(
     *             required={"supplier_id", "tipodocumento_id", "purchase_date", "details"},
     *             @OA\Property(property="supplier_id", type="integer", example=1),
     *             @OA\Property(property="tipodocumento_id", type="integer", example=2),
     *             @OA\Property(property="purchase_date", type="string", format="date", example="2025-11-05"),
     *             @OA\Property(
     *                 property="details",
     *                 type="array",
     *                 @OA\Items(
     *                     type="object",
     *                     required={"product_id","quantity","unit_cost"},
     *                     @OA\Property(property="product_id", type="integer", example=3),
     *                     @OA\Property(property="quantity", type="integer", example=5),
     *                     @OA\Property(property="unit_cost", type="number", format="float", example=120.50)
     *                 )
     *             )
     *         )
     *     ),
     *     @OA\Response(response=201, description="Compra registrada exitosamente"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function store(Request $request)
    {
        try {
            $details = $request->input('details');
            if (!is_array($details) || empty($details)) {
                return response()->json(['message' => 'Los detalles de la compra no son válidos.'], 422);
            }

            $validated = $request->validate([
                'supplier_id' => 'required|exists:suppliers,id',
                'tipodocumento_id' => 'required|integer',
                'purchase_date' => 'required|date',
                'details' => 'required|array',
                'details.*.product_id' => 'required|exists:products,id',
                'details.*.quantity' => 'required|integer|min:1',
                'details.*.unit_cost' => 'required|numeric|min:0',
            ]);

            $purchase = DB::transaction(function () use ($request, $details) {
                $total = collect($details)->sum(fn($d) => $d['quantity'] * $d['unit_cost']);

                $purchase = Purchase::create([
                    'supplier_id' => $request->supplier_id,
                    'user_id' => $request->user()->id ?? null,
                    'tipodocumento_id' => $request->tipodocumento_id,
                    'total_cost' => $total,
                    'purchase_date' => $request->purchase_date,
                    'status' => 'completed',
                ]);

                foreach ($details as $item) {
                    PurchaseDetail::create([
                        'purchase_id' => $purchase->id,
                        'product_id' => $item['product_id'],
                        'quantity' => $item['quantity'],
                        'unit_cost' => $item['unit_cost'],
                        'subtotal' => $item['quantity'] * $item['unit_cost'],
                    ]);

                    // Actualizar inventario
                    Inventory::create([
                        'product_id' => $item['product_id'],
                        'type' => 'purchase',
                        'quantity' => $item['quantity'],
                        'reason' => 'Compra ID: ' . $purchase->id,
                        'user_id' => $request->user()->id ?? null,
                    ]);

                    // Actualizar stock
                    $product = Product::find($item['product_id']);
                    $product->quantity += $item['quantity'];
                    $product->save();
                }

                // Registrar transacción
                Transaction::create([
                    'type' => 'purchase',
                    'amount' => $total,
                    'reference_id' => $purchase->id,
                    'description' => 'Compra ID: ' . $purchase->id,
                    'user_id' => $request->user()->id ?? null,
                ]);

                // Generar PDF y QR
                $pdfPath = $this->generateCompraPDF($purchase);
                $purchase->pdf_path = $pdfPath;
                $purchase->save();

                return $purchase;
            });

            return response()->json([
                'message' => 'Compra registrada exitosamente.',
                'data' => $purchase->load('details', 'supplier')
            ], 201);

        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json(['message' => 'Datos inválidos', 'errors' => $e->errors()], 422);
        } catch (\Exception $e) {
            Log::error('Error al registrar compra', ['error' => $e->getMessage()]);
            return response()->json(['message' => 'Error interno del servidor'], 500);
        }
    }

    /**
     * @OA\Get(
     *     path="/api/purchases/{id}",
     *     summary="Obtener detalle completo de una compra",
     *     description="Devuelve toda la información de una compra, incluyendo proveedor, usuario, tipo de documento, productos y enlace al PDF.",
     *     tags={"Compras"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         description="ID de la compra a consultar",
     *         @OA\Schema(type="integer", example=12)
     *     ),
     *     @OA\Response(
     *         response=200,
     *         description="Detalle obtenido correctamente",
     *         @OA\JsonContent(
     *             @OA\Property(property="message", type="string", example="Detalle de compra obtenido correctamente."),
     *             @OA\Property(
     *                 property="data",
     *                 type="object",
     *                 @OA\Property(property="id", type="integer", example=12),
     *                 @OA\Property(property="purchase_date", type="string", example="2025-11-05"),
     *                 @OA\Property(property="total_cost", type="number", example=1450.75),
     *                 @OA\Property(property="status", type="string", example="completed"),
     *                 @OA\Property(property="pdf_path", type="string", example="storage/compras/compra-12.pdf"),
     *                 @OA\Property(
     *                     property="supplier",
     *                     type="object",
     *                     @OA\Property(property="id", type="integer", example=3),
     *                     @OA\Property(property="name", type="string", example="Proveedor S.A."),
     *                     @OA\Property(property="email", type="string", example="ventas@proveedor.com"),
     *                     @OA\Property(property="phone", type="string", example="+51987654321")
     *                 ),
     *                 @OA\Property(
     *                     property="user",
     *                     type="object",
     *                     @OA\Property(property="id", type="integer", example=1),
     *                     @OA\Property(property="name", type="string", example="Admin AnderCode"),
     *                     @OA\Property(property="email", type="string", example="admin@correo.com")
     *                 ),
     *                 @OA\Property(
     *                     property="tipodocumento",
     *                     type="object",
     *                     @OA\Property(property="id", type="integer", example=2),
     *                     @OA\Property(property="name", type="string", example="Factura"),
     *                     @OA\Property(property="description", type="string", example="Documento fiscal para compras mayores")
     *                 ),
     *                 @OA\Property(
     *                     property="details",
     *                     type="array",
     *                     @OA\Items(
     *                         type="object",
     *                         @OA\Property(property="id", type="integer", example=8),
     *                         @OA\Property(property="product_id", type="integer", example=5),
     *                         @OA\Property(property="quantity", type="integer", example=10),
     *                         @OA\Property(property="unit_cost", type="number", example=45.50),
     *                         @OA\Property(property="subtotal", type="number", example=455.00),
     *                         @OA\Property(
     *                             property="product",
     *                             type="object",
     *                             @OA\Property(property="id", type="integer", example=5),
     *                             @OA\Property(property="name", type="string", example="Teclado Mecánico RGB"),
     *                             @OA\Property(property="price", type="number", example=89.99)
     *                         )
     *                     )
     *                 )
     *             )
     *         )
     *     ),
     *     @OA\Response(response=404, description="Compra no encontrada"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function show($id)
    {
        try {
            $purchase = Purchase::with([
                'supplier',
                'user',
                'tipodocumento',
                'details.product'
            ])->find($id);

            if (!$purchase) {
                Log::warning('Compra no encontrada', ['id' => $id]);
                return response()->json(['message' => 'Compra no encontrada.'], 404);
            }

            return response()->json([
                'message' => 'Detalle de compra obtenido correctamente.',
                'data' => $purchase
            ], 200);

        } catch (\Exception $e) {
            Log::error('Error al obtener detalle de compra', [
                'error' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);

            return response()->json(['message' => 'Error interno del servidor'], 500);
        }
    }

    /**
     * Genera y guarda el PDF de la compra con un código QR.
     */
    private function generateCompraPDF($purchase)
    {
        $pdfFileName = 'compra-' . $purchase->id . '.pdf';
        $pdfFilePath = 'compras/' . $pdfFileName;
        $pdfUrl = url('storage/' . $pdfFilePath);

        // Generar QR en SVG
        $qrPath = 'compras/qr-' . $purchase->id . '.svg';
        Storage::disk('public')->put($qrPath, QrCode::format('svg')->size(150)->generate($pdfUrl));

        $qrBase64 = base64_encode(Storage::disk('public')->get($qrPath));

        // Generar PDF
        $pdf = Pdf::loadView('pdf.compra', ['compra' => $purchase, 'qrBase64' => $qrBase64]);
        Storage::disk('public')->put($pdfFilePath, $pdf->output());

        return 'storage/' . $pdfFilePath;
    }
}
