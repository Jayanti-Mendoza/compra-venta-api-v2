<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class TipoDocumento extends Model
{
    use HasFactory;

    /**
     * Nombre real de la tabla en la BD
     */
    protected $table = 'tipodocumento';

    /**
     * Campos asignables
     */
    protected $fillable = [
        'name',
        'description',
        'type',
    ];

    /**
     * Relación: un tipo de documento puede usarse en muchas compras
     */
    public function purchases()
    {
        return $this->hasMany(Purchase::class, 'tipodocumento_id');
    }

    /**
     * Relación: un tipo de documento puede usarse en muchas ventas
     */
    public function sales()
    {
        return $this->hasMany(Sale::class, 'tipodocumento_id');
    }
}
