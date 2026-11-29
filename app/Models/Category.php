<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Category extends Model
{
    use HasFactory;

    /**
     * Nombre real de la tabla en la base de datos.
     */
    protected $table = 'categories';

    /**
     * Desactivar timestamps automáticos de Eloquent porque se usan columnas BIGINT (created_at / update_at).
     */
    public $timestamps = false;

    /**
     * Campos asignables de forma masiva.
     */
    protected $fillable = [
        'name',
        'description',
        'created_at',
        'update_at',
    ];

    /**
     * Relación: una categoría puede tener muchos productos.
     */
    public function products()
    {
        return $this->hasMany(Product::class, 'category_id');
    }
}