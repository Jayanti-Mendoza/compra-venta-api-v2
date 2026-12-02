<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use App\Models\Inventory;
use App\Models\Purchase;
use App\Models\Sale;
use Carbon\Carbon;

/**
 * @OA\Tag(
 *     name="Inventarios",
 *     description="Endpoints para la gestión del inventario del sistema"
 * )
 */
class InventoryController extends Controller
{
    /**
     * @OA\Get(
     *     path="/api/inventories",
     *     summary="Listar movimientos de inventario (filtro por fechas)",
     *     description="Devuelve un listado de movimientos de inventario (entradas y salidas) con opción de filtrar entre dos fechas.",
     *     tags={"Inventarios"},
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
     *     @OA\Response(response=200, description="Listado de inventario obtenido correctamente"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function index(Request $request)
    {
        try {
            $startDate = $request->input('start_date');
            $endDate = $request->input('end_date');

            $query = Inventory::with(['product', 'user'])->orderBy('created_at', 'desc');

            if ($startDate && $endDate) {
                $query->whereBetween('created_at', [
                    Carbon::parse($startDate)->startOfDay(),
                    Carbon::parse($endDate)->endOfDay()
                ]);
            }

            $inventories = $query->get();

            Log::info('Listado de inventarios obtenido', [
                'total' => $inventories->count(),
                'filtro' => $request->only(['start_date', 'end_date']),
            ]);

            return response()->json([
                'message' => 'Listado de inventarios obtenido correctamente.',
                'data' => $inventories
            ], 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener listado de inventarios', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error al obtener el listado de inventario.'], 500);
        }
    }

    /**
     * @OA\Get(
     *     path="/api/inventories/{id}",
     *     summary="Obtener detalle de un movimiento de inventario",
     *     description="Devuelve el detalle de un movimiento de inventario, incluyendo los datos del documento asociado (Compra o Venta).",
     *     tags={"Inventarios"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Parameter(
     *         name="id",
     *         in="path",
     *         required=true,
     *         description="ID del movimiento de inventario",
     *         @OA\Schema(type="integer", example=25)
     *     ),
     *     @OA\Response(response=200, description="Detalle obtenido correctamente"),
     *     @OA\Response(response=404, description="Movimiento no encontrado o sin detalles válidos"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function show($id)
    {
        try {
            $inventory = Inventory::with(['product', 'user'])->find($id);

            if (!$inventory) {
                Log::warning('Movimiento de inventario no encontrado', ['id' => $id]);
                return response()->json(['message' => 'Movimiento de inventario no encontrado.'], 404);
            }

            // Extraer el tipo de documento y el ID de referencia
            preg_match('/(Compra|Venta) ID: (\d+)/', $inventory->reason, $matches);

            if (!$matches) {
                return response()->json(['message' => 'No se encontró un ID válido en el campo reason.'], 404);
            }

            $tipo = $matches[1];
            $referenciaId = $matches[2];
            $detalle = null;

            if ($tipo === 'Compra') {
                $detalle = Purchase::with(['details.product', 'supplier', 'user', 'tipodocumento'])
                    ->find($referenciaId);
            } elseif ($tipo === 'Venta') {
                $detalle = Sale::with(['details.product', 'customer', 'user', 'tipodocumento'])
                    ->find($referenciaId);
            }

            if (!$detalle) {
                return response()->json(['message' => 'No se encontraron detalles asociados.'], 404);
            }

            return response()->json([
                'message' => "Detalle de {$tipo} obtenido correctamente.",
                'tipo' => $tipo,
                'inventario' => $inventory,
                'detalle' => $detalle
            ], 200);
        } catch (\Exception $e) {
            Log::error('Error al obtener detalle de inventario', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
            ]);
            return response()->json(['message' => 'Error interno del servidor'], 500);
        }
    }
}
