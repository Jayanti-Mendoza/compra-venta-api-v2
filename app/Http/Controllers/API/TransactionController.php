<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use App\Models\Transaction;
use App\Models\Purchase;
use App\Models\Sale;
use Carbon\Carbon;

/**
 * @OA\Tag(
 *     name="Transacciones",
 *     description="Endpoints para la gestión de las transacciones financieras del sistema"
 * )
 */
class TransactionController extends Controller
{
    /**
     * @OA\Get(
     *     path="/api/transactions",
     *     summary="Listar transacciones (con filtro por fechas)",
     *     description="Devuelve un listado de transacciones realizadas, con posibilidad de filtrar entre dos fechas. Incluye el usuario asociado.",
     *     tags={"Transacciones"},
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
     *     @OA\Response(response=200, description="Listado obtenido correctamente"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function index(Request $request)
    {
        try {
            $startDate = $request->input('start_date');
            $endDate = $request->input('end_date');

            $query = Transaction::with('user')->orderBy('created_at', 'desc');

            if ($startDate && $endDate) {
                $query->whereBetween('created_at', [
                    Carbon::parse($startDate)->startOfDay(),
                    Carbon::parse($endDate)->endOfDay()
                ]);
            }

            $transactions = $query->get();

            Log::info('Listado de transacciones obtenido', [
                'total' => $transactions->count(),
                'filtro' => $request->only(['start_date', 'end_date']),
            ]);

            return response()->json([
                'message' => 'Listado de transacciones obtenido correctamente.',
                'data' => $transactions
            ], 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener listado de transacciones', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error al obtener las transacciones.'], 500);
        }
    }

    /**
     * @OA\Get(
     *     path="/api/transactions/{id}",
     *     summary="Obtener detalle de una transacción",
     *     description="Devuelve los datos completos de una transacción, incluyendo su documento asociado (Compra o Venta) y sus detalles.",
     *     tags={"Transacciones"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         description="ID de la transacción",
     *         @OA\Schema(type="integer", example=15)
     *     ),
     *     @OA\Response(response=200, description="Detalle obtenido correctamente"),
     *     @OA\Response(response=404, description="Transacción no encontrada"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function show($id)
    {
        try {
            $transaction = Transaction::with('user')->find($id);

            if (!$transaction) {
                Log::warning('Transacción no encontrada', ['id' => $id]);
                return response()->json(['message' => 'Transacción no encontrada.'], 404);
            }

            $detalle = null;
            $pdfUrl = null;

            if ($transaction->type === 'purchase') {
                $detalle = Purchase::with(['details.product', 'supplier', 'user', 'tipodocumento'])->find($transaction->reference_id);
                if ($detalle && $detalle->pdf_path) {
                    $pdfUrl = url($detalle->pdf_path);
                }
            } elseif ($transaction->type === 'sale') {
                $detalle = Sale::with(['details.product', 'customer', 'user', 'tipodocumento'])->find($transaction->reference_id);
                if ($detalle && $detalle->pdf_path) {
                    $pdfUrl = url($detalle->pdf_path);
                }
            }

            if (!$detalle) {
                return response()->json(['message' => 'No se encontraron detalles asociados.'], 404);
            }

            return response()->json([
                'message' => 'Detalle de transacción obtenido correctamente.',
                'data' => [
                    'transaction' => $transaction,
                    'documento' => $detalle,
                    'pdf_url' => $pdfUrl,
                ]
            ], 200);

        } catch (\Exception $e) {
            Log::error('Error al obtener detalle de transacción', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error interno del servidor'], 500);
        }
    }
}
