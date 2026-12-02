<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use Barryvdh\DomPDF\Facade\Pdf;
use SimpleSoftwareIO\QrCode\Facades\QrCode;

use App\Models\Sale;
use App\Models\SaleDetail;
use App\Models\Product;
use App\Models\Inventory;
use App\Models\Transaction;

class SaleController extends Controller
{
    /**
     * @OA\Get(
     *     path="/api/sales",
     *     summary="Listar ventas (con filtro por rango de fechas)",
     *     description="Devuelve un listado de ventas con datos del cliente, usuario y tipo de documento. Si se especifican fechas, filtra entre esas fechas.",
     *     tags={"Ventas"},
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
     *     @OA\Response(response=200, description="Listado de ventas obtenido correctamente"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function index(Request $request)
    {
        try {
            $query = Sale::with(['customer', 'tipodocumento', 'user'])
                ->orderBy('sale_date', 'desc');

            if ($request->filled('start_date') && $request->filled('end_date')) {
                $query->whereBetween('sale_date', [$request->start_date, $request->end_date]);
            }

            $sales = $query->get();

            Log::info('Listado de ventas obtenido', [
                'total' => $sales->count(),
                'filtro' => $request->only(['start_date', 'end_date']),
            ]);

            return response()->json([
                'message' => 'Listado de ventas obtenido correctamente.',
                'data' => $sales
            ], 200);

        } catch (\Exception $e) {
            Log::error('Error al obtener listado de ventas', ['message' => $e->getMessage()]);
            return response()->json(['message' => 'Error al obtener las ventas.'], 500);
        }
    }

    /**
     * @OA\Post(
     *     path="/api/sales",
     *     summary="Registrar una nueva venta",
     *     description="Registra una venta, genera los detalles, descuenta del inventario, crea una transacción y genera el PDF automáticamente.",
     *     tags={"Ventas"},
     *     security={{"bearerAuth":{}}},
     *     @OA\RequestBody(
     *         required=true,
     *         @OA\JsonContent(
     *             required={"customer_id", "tipodocumento_id", "sale_date", "details"},
     *             @OA\Property(property="customer_id", type="integer", example=2),
     *             @OA\Property(property="tipodocumento_id", type="integer", example=1),
     *             @OA\Property(property="sale_date", type="string", format="date", example="2025-11-05"),
     *             @OA\Property(
     *                 property="details",
     *                 type="array",
     *                 @OA\Items(
     *                     type="object",
     *                     required={"product_id","quantity","unit_price"},
     *                     @OA\Property(property="product_id", type="integer", example=5),
     *                     @OA\Property(property="quantity", type="integer", example=3),
     *                     @OA\Property(property="unit_price", type="number", example=150.75)
     *                 )
     *             )
     *         )
     *     ),
     *     @OA\Response(response=201, description="Venta registrada exitosamente"),
     *     @OA\Response(response=422, description="Datos inválidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function store(Request $request)
    {
        try {
            $details = $request->input('details');
            if (!is_array($details) || empty($details)) {
                return response()->json(['message' => 'Los detalles de la venta no son válidos.'], 422);
            }

            $validated = $request->validate([
                'customer_id' => 'required|exists:customers,id',
                'tipodocumento_id' => 'required|integer',
                'sale_date' => 'required|date',
                'details' => 'required|array',
                'details.*.product_id' => 'required|exists:products,id',
                'details.*.quantity' => 'required|integer|min:1',
                'details.*.unit_price' => 'required|numeric|min:0',
            ]);

            $sale = DB::transaction(function () use ($request, $details) {
                $total = collect($details)->sum(fn($d) => $d['quantity'] * $d['unit_price']);

                $sale = Sale::create([
                    'customer_id' => $request->customer_id,
                    'user_id' => $request->user()->id ?? null,
                    'tipodocumento_id' => $request->tipodocumento_id,
                    'total_price' => $total,
                    'sale_date' => $request->sale_date,
                    'status' => 'completed',
                ]);

                foreach ($details as $item) {
                    SaleDetail::create([
                        'sale_id' => $sale->id,
                        'product_id' => $item['product_id'],
                        'quantity' => $item['quantity'],
                        'unit_price' => $item['unit_price'],
                        'subtotal' => $item['quantity'] * $item['unit_price'],
                    ]);

                    // Actualizar inventario (salida)
                    Inventory::create([
                        'product_id' => $item['product_id'],
                        'type' => 'sale',
                        'quantity' => -$item['quantity'],
                        'reason' => 'Venta ID: ' . $sale->id,
                        'user_id' => $request->user()->id ?? null,
                    ]);

                    // Descontar stock
                    $product = Product::find($item['product_id']);
                    $product->quantity -= $item['quantity'];
                    $product->save();
                }

                // Registrar transacción
                Transaction::create([
                    'type' => 'sale',
                    'amount' => $total,
                    'reference_id' => $sale->id,
                    'description' => 'Venta ID: ' . $sale->id,
                    'user_id' => $request->user()->id ?? null,
                ]);

                // Generar PDF y QR
                $pdfPath = $this->generateSalePDF($sale);
                $sale->pdf_path = $pdfPath;
                $sale->save();

                return $sale;
            });

            return response()->json([
                'message' => 'Venta registrada exitosamente.',
                'data' => $sale->load('details.product', 'customer', 'tipodocumento', 'user')
            ], 201);

        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json(['message' => 'Datos inválidos', 'errors' => $e->errors()], 422);
        } catch (\Exception $e) {
            Log::error('Error al registrar venta', ['error' => $e->getMessage()]);
            return response()->json(['message' => 'Error interno del servidor'], 500);
        }
    }

    /**
     * @OA\Get(
     *     path="/api/sales/{id}",
     *     summary="Obtener detalle completo de una venta",
     *     description="Devuelve toda la información de una venta, incluyendo cliente, usuario, tipo de documento, productos y enlace al PDF.",
     *     tags={"Ventas"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(name="id", in="path", required=true, @OA\Schema(type="integer")),
     *     @OA\Response(response=200, description="Detalle obtenido correctamente"),
     *     @OA\Response(response=404, description="Venta no encontrada"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function show($id)
    {
        try {
            $sale = Sale::with([
                'customer',
                'user',
                'tipodocumento',
                'details.product'
            ])->find($id);

            if (!$sale) {
                Log::warning('Venta no encontrada', ['id' => $id]);
                return response()->json(['message' => 'Venta no encontrada.'], 404);
            }

            return response()->json([
                'message' => 'Detalle de venta obtenido correctamente.',
                'data' => $sale
            ], 200);

        } catch (\Exception $e) {
            Log::error('Error al obtener detalle de venta', ['error' => $e->getMessage()]);
            return response()->json(['message' => 'Error interno del servidor'], 500);
        }
    }

    /**
     * Genera y guarda el PDF de la venta con un código QR.
     */
    private function generateSalePDF($sale)
    {
        $pdfFileName = 'venta-' . $sale->id . '.pdf';
        $pdfFilePath = 'ventas/' . $pdfFileName;
        $pdfUrl = url('storage/' . $pdfFilePath);

        // Generar QR en SVG
        $qrPath = 'ventas/qr-' . $sale->id . '.svg';
        Storage::disk('public')->put($qrPath, QrCode::format('svg')->size(150)->generate($pdfUrl));

        $qrBase64 = base64_encode(Storage::disk('public')->get($qrPath));

        // Generar PDF (reutiliza tu vista pdf/venta.blade.php)
        $pdf = Pdf::loadView('pdf.venta', ['venta' => $sale, 'qrBase64' => $qrBase64]);
        Storage::disk('public')->put($pdfFilePath, $pdf->output());

        return 'storage/' . $pdfFilePath;
    }
}
