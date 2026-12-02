<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Carbon\Carbon;

use App\Models\Sale;
use App\Models\Purchase;
use App\Models\User;
use App\Models\Category;
use App\Models\Product;
use App\Models\SaleDetail;
use App\Models\PurchaseDetail;

/**
 * @OA\Tag(
 *     name="Dashboard",
 *     description="Endpoints para obtener información resumida y datos de gráficos"
 * )
 */
class DashboardController extends Controller
{
    /**
     * @OA\Get(
     *     path="/api/dashboard/chart-data",
     *     summary="Obtener datos de ventas y compras por mes",
     *     description="Devuelve los totales de ventas y compras de los últimos 6 meses, junto con el total acumulado general.",
     *     tags={"Dashboard"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Response(response=200, description="Datos de gráfico obtenidos correctamente"),
     *     @OA\Response(response=500, description="Error interno del servidor")
     * )
     */
    public function getChartData()
    {
        try {
            $ventas = Sale::select(
                    DB::raw("SUM(total_price) as total"),
                    DB::raw("DATE_FORMAT(sale_date, '%Y-%m') as month")
                )
                ->where('sale_date', '>=', Carbon::now()->subMonths(6))
                ->groupBy('month')
                ->orderBy('month')
                ->get();

            $compras = Purchase::select(
                    DB::raw("SUM(total_cost) as total"),
                    DB::raw("DATE_FORMAT(purchase_date, '%Y-%m') as month")
                )
                ->where('purchase_date', '>=', Carbon::now()->subMonths(6))
                ->groupBy('month')
                ->orderBy('month')
                ->get();

            $totalVentas = Sale::sum('total_price');
            $totalCompras = Purchase::sum('total_cost');

            return response()->json([
                'message' => 'Datos de gráfico obtenidos correctamente.',
                'ventas' => $ventas,
                'compras' => $compras,
                'totalVentas' => $totalVentas,
                'totalCompras' => $totalCompras,
            ], 200);
        } catch (\Exception $e) {
            Log::error('Error en getChartData', ['error' => $e->getMessage()]);
            return response()->json(['message' => 'Error al obtener los datos del gráfico.'], 500);
        }
    }

    /**
     * @OA\Get(
     *     path="/api/dashboard/stats",
     *     summary="Obtener estadísticas generales del sistema",
     *     description="Devuelve los totales de categorías, productos, compras, ventas y usuarios para mostrar en tarjetas del dashboard.",
     *     tags={"Dashboard"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Response(response=200, description="Estadísticas obtenidas correctamente")
     * )
     */
    public function getDashboardStats()
    {
        try {
            $data = [
                'totalCategorias' => Category::count(),
                'totalProductos' => Product::count(),
                'totalCompras' => Purchase::count(),
                'totalVentas' => Sale::count(),
                'totalUsuarios' => User::count(),
            ];

            return response()->json([
                'message' => 'Estadísticas generales obtenidas correctamente.',
                'data' => $data,
            ], 200);
        } catch (\Exception $e) {
            Log::error('Error en getDashboardStats', ['error' => $e->getMessage()]);
            return response()->json(['message' => 'Error al obtener estadísticas.'], 500);
        }
    }

    /**
     * @OA\Get(
     *     path="/api/dashboard/product-distribution",
     *     summary="Obtener distribución de productos vendidos y comprados",
     *     description="Devuelve los 5 productos más vendidos y los 5 más comprados para gráficos de pastel o barras.",
     *     tags={"Dashboard"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Response(response=200, description="Distribución de productos obtenida correctamente")
     * )
     */
    public function getProductDistribution()
    {
        try {
            // Productos más vendidos
            $ventas = SaleDetail::select(
                    'products.name as producto',
                    DB::raw('SUM(detalle_ventas.quantity) as total_vendido')
                )
                ->join('products', 'detalle_ventas.product_id', '=', 'products.id')
                ->groupBy('products.name')
                ->orderByDesc('total_vendido')
                ->limit(5)
                ->get();

            // Productos más comprados
            $compras = PurchaseDetail::select(
                    'products.name as producto',
                    DB::raw('SUM(detalle_compras.quantity) as total_comprado')
                )
                ->join('products', 'detalle_compras.product_id', '=', 'products.id')
                ->groupBy('products.name')
                ->orderByDesc('total_comprado')
                ->limit(5)
                ->get();

            return response()->json([
                'message' => 'Distribución de productos obtenida correctamente.',
                'ventas' => $ventas,
                'compras' => $compras,
            ], 200);
        } catch (\Exception $e) {
            Log::error('Error en getProductDistribution', ['error' => $e->getMessage()]);
            return response()->json(['message' => 'Error al obtener la distribución de productos.'], 500);
        }
    }

    /**
     * @OA\Get(
     *     path="/api/dashboard/top-customers-suppliers",
     *     summary="Obtener Top 5 clientes y proveedores",
     *     description="Devuelve los 5 clientes con mayor monto de ventas y los 5 proveedores con mayor monto de compras para gráficos comparativos.",
     *     tags={"Dashboard"},
     *     security={{"bearerAuth":{}}},
     *     @OA\Response(response=200, description="Top clientes y proveedores obtenido correctamente")
     * )
     */
    public function getTopCustomersSuppliers()
    {
        try {
            $topClientes = Sale::select(
                    'customers.name as cliente',
                    DB::raw('SUM(ventas.total_price) as total_ventas')
                )
                ->join('customers', 'ventas.customer_id', '=', 'customers.id')
                ->groupBy('customers.name')
                ->orderByDesc('total_ventas')
                ->limit(5)
                ->get();

            $topProveedores = Purchase::select(
                    'suppliers.name as proveedor',
                    DB::raw('SUM(compras.total_cost) as total_compras')
                )
                ->join('suppliers', 'compras.supplier_id', '=', 'suppliers.id')
                ->groupBy('suppliers.name')
                ->orderByDesc('total_compras')
                ->limit(5)
                ->get();

            return response()->json([
                'message' => 'Top clientes y proveedores obtenido correctamente.',
                'topClientes' => $topClientes,
                'topProveedores' => $topProveedores,
            ], 200);
        } catch (\Exception $e) {
            Log::error('Error en getTopCustomersSuppliers', ['error' => $e->getMessage()]);
            return response()->json(['message' => 'Error al obtener datos de top clientes/proveedores.'], 500);
        }
    }
}
