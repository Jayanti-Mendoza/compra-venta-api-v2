<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Transaction extends Model
{
    use HasFactory;

    /**
     * Nombre real de la tabla en la BD
     */
    protected $table = 'transactions';

    /**
     * Campos asignables
     */
    protected $fillable = [
        'type',     // 'compra' o 'venta'
        'amount',
        'reference_id',
        'description',
        'user_id',
    ];

    /**
     * Relación: la transacción pertenece a un usuario
     */
    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    /**
     * Relación: si la transacción está vinculada a una compra
     */
    public function purchase()
    {
        return $this->belongsTo(Purchase::class, 'reference_id')
            ->where('type', 'compra');
    }

    /**
     * Relación: si la transacción está vinculada a una venta
     */
    public function sale()
    {
        return $this->belongsTo(Sale::class, 'reference_id')
            ->where('type', 'venta');
    }
}
