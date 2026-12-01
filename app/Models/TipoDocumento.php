<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class TipoDocumento extends Model
{
    use HasFactory;

    /** Nombre real de la BD */
    protected $table = 'tipodocumento';

    /** Desactivar timestamps si la tabla no tiene created_at / updated_at */
    public $timestamps = false;

    /** Campos asignables */
    protected $fillable = [
        'name',
        'description',
        'type',
        'created_at',
        'update_at',
    ];

    /** Relación: un tipo de documento puede usarse en muchas compras */
    public function purchase()
    {
        return $this->hasMany(Purchase::class, 'tipodocumento_id');
    }

    /** Relación: un tipo de documento puede usarse en muchas ventas */
    public function sales()
    {
        return $this->hasMany(Sale::class, 'tipodocumento_id');
    }
}