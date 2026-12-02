<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Product extends Model
{
    use HasFactory;

        /**
     * Nombre real de la tabla en la BD
     */
    protected $table = 'products';

    /**
     * Campos asignables
     */
    protected $fillable = [
        'user_id',
        'name',
        'description',
        'price',
        'quantity',
        'category_id',
        'status',
        'barcode',
        'qrcode',
        'fechvencimiento',
    ];

    /**
     * Relación: un producto pertenece a una categoría
     */
    public function category()
    {
        return $this->belongsTo(Category::class, 'category_id');
    }

    /**
     * Relación: un producto fue creado por un usuario
     */
    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    /**
     * Relación: un producto puede tener muchas imágenes
     */
    public function images()
    {
        return $this->hasMany(ProductImage::class, 'product_id');
    }

    /**
     * Relación: un producto puede aparecer en muchos detalles de compra
     */
    public function purchaseDetails()
    {
        return $this->hasMany(PurchaseDetail::class, 'product_id');
    }

    /**
     * Relación: un producto puede aparecer en muchos detalles de venta
     */
    public function saleDetails()
    {
        return $this->hasMany(SaleDetail::class, 'product_id');
    }

    /**
     * Relación: un producto puede tener muchos movimientos de inventario
     */
    public function inventories()
    {
        return $this->hasMany(Inventory::class, 'product_id');
    }
}
