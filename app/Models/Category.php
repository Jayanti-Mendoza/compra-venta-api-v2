<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Category extends Model
{
    use HasFactory;

    /**
     * Nombre real de la tabla en la BD
     */
    protected $table = 'categories';

    /**
     * Campos asignables
     */
    protected $fillable = [
        'name',
        'description',
    ];

    /**
     * Relación: una categoría tiene muchos productos
     */
    public function products()
    {
        return $this->hasMany(Product::class, 'category_id');
    }
}
