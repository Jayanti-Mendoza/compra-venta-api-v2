<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Purchase extends Model
{
    use HasFactory;

     /**
     * Nombre real de la tabla en la BD
     */
    protected $table = 'compras';

    /**
     * Campos asignables
     */
    protected $fillable = [
        'supplier_id',
        'user_id',
        'tipodocumento_id',
        'total_cost',
        'purchase_date',
        'status',
        'pdf_path',
    ];

    /**
     * Relación: una compra pertenece a un proveedor
     */
    public function supplier()
    {
        return $this->belongsTo(Supplier::class, 'supplier_id');
    }

    /**
     * Relación: una compra fue registrada por un usuario
     */
    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    /**
     * Relación: una compra tiene un tipo de documento
     */
    public function tipoDocumento()
    {
        return $this->belongsTo(TipoDocumento::class, 'tipodocumento_id');
    }

    /**
     * Relación: una compra tiene muchos detalles
     */
    public function details()
    {
        return $this->hasMany(PurchaseDetail::class, 'purchase_id');
    }

    /**
     * Relación: una compra puede tener una transacción asociada
     */
    public function transaction()
    {
        return $this->hasOne(Transaction::class, 'reference_id')
            ->where('type', 'compra');
    }

    /**
     * Relación: una compra puede generar movimientos de inventario
     */
    public function inventories()
    {
        return $this->hasMany(Inventory::class, 'reference_id')
            ->where('reason', 'like', 'Compra%');
    }
}
