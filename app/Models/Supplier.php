<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Supplier extends Model
{
    use HasFactory;

    /**
     * Nombre real de la tabla en la BD
     */
    protected $table = 'suppliers';

    /**
     * Campos asignables
     */
    protected $fillable = [
        'ruc',
        'name',
        'email',
        'phone',
        'address',
        'photo',
        'status',
    ];

    /**
     * Relación: un proveedor puede tener muchas compras
     */
    public function purchases()
    {
        return $this->hasMany(Purchase::class, 'supplier_id');
    }
}
