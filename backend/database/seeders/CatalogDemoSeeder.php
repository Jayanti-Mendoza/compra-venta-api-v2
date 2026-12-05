<?php

namespace Database\Seeders;

use App\Models\Brand;
use App\Models\Category;
use App\Models\Product;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Schema;
use RuntimeException;

class CatalogDemoSeeder extends Seeder
{
    public function run(): void
    {
        foreach (['brands', 'categories', 'products', 'users'] as $table) {
            if (! Schema::hasTable($table)) {
                throw new RuntimeException("No existe la tabla '{$table}'. Ejecuta primero las migraciones correspondientes.");
            }
        }

        foreach ([
            'brands' => ['name', 'slug', 'description'],
            'categories' => ['name', 'slug', 'description'],
            'products' => ['category_id', 'brand_id', 'name', 'slug', 'description', 'price', 'price2', 'stock', 'image', 'status'],
            'users' => ['name', 'email', 'password', 'phone', 'role', 'address'],
        ] as $table => $columns) {
            foreach ($columns as $column) {
                if (! Schema::hasColumn($table, $column)) {
                    throw new RuntimeException("Falta la columna {$table}.{$column}; revisa y ejecuta las migraciones del esquema ecommerce.");
                }
            }
        }

        $brands = [
            ['name' => 'Nike', 'slug' => 'nike', 'description' => 'Ropa, calzado y accesorios deportivos.'],
            ['name' => 'Sony', 'slug' => 'sony', 'description' => 'Electrónica de consumo, audio y entretenimiento.'],
            ['name' => 'Adidas', 'slug' => 'adidas', 'description' => 'Calzado, ropa y equipo deportivo.'],
            ['name' => 'Samsung', 'slug' => 'samsung', 'description' => 'Electrónica, teléfonos y dispositivos para el hogar.'],
        ];

        $brandIds = [];
        foreach ($brands as $attributes) {
            // Conserva Sony/Nike u otras marcas ya existentes con ese slug.
            $brand = Brand::firstOrCreate(['slug' => $attributes['slug']], $attributes);
            $brandIds[$attributes['slug']] = $brand->id;
        }

        $categories = [
            ['name' => 'Calzado deportivo', 'slug' => 'calzado-deportivo', 'description' => 'Tenis para entrenamiento y uso diario.'],
            ['name' => 'Ropa deportiva', 'slug' => 'ropa-deportiva', 'description' => 'Prendas para actividad física y uso casual.'],
            ['name' => 'Audio', 'slug' => 'audio', 'description' => 'Audífonos y equipos de sonido.'],
            ['name' => 'Teléfonos', 'slug' => 'telefonos', 'description' => 'Teléfonos inteligentes y accesorios.'],
        ];

        $categoryIds = [];
        foreach ($categories as $attributes) {
            $category = Category::updateOrCreate(['slug' => $attributes['slug']], $attributes);
            $categoryIds[$attributes['slug']] = $category->id;
        }

        $products = [
            ['name' => 'Nike Air Max 270', 'slug' => 'nike-air-max-270', 'description' => 'Tenis ligeros para uso diario con unidad Air visible.', 'price' => 2899.00, 'price2' => 2499.00, 'stock' => 18, 'image' => 'products/nike-air-max-270.jpg', 'status' => 'active', 'category_id' => $categoryIds['calzado-deportivo'], 'brand_id' => $brandIds['nike']],
            ['name' => 'Nike Revolution 7', 'slug' => 'nike-revolution-7', 'description' => 'Calzado cómodo para correr y entrenar.', 'price' => 1699.00, 'price2' => null, 'stock' => 24, 'image' => 'products/nike-revolution-7.jpg', 'status' => 'active', 'category_id' => $categoryIds['calzado-deportivo'], 'brand_id' => $brandIds['nike']],
            ['name' => 'Adidas Essentials Hoodie', 'slug' => 'adidas-essentials-hoodie', 'description' => 'Sudadera de algodón para entrenamiento y descanso.', 'price' => 1199.00, 'price2' => 999.00, 'stock' => 15, 'image' => 'products/adidas-essentials-hoodie.jpg', 'status' => 'active', 'category_id' => $categoryIds['ropa-deportiva'], 'brand_id' => $brandIds['adidas']],
            ['name' => 'Sony WH-CH720N', 'slug' => 'sony-wh-ch720n', 'description' => 'Audífonos inalámbricos con cancelación de ruido.', 'price' => 2499.00, 'price2' => null, 'stock' => 12, 'image' => 'products/sony-wh-ch720n.jpg', 'status' => 'active', 'category_id' => $categoryIds['audio'], 'brand_id' => $brandIds['sony']],
            ['name' => 'Sony WF-C700N', 'slug' => 'sony-wf-c700n', 'description' => 'Audífonos compactos inalámbricos con cancelación de ruido.', 'price' => 1799.00, 'price2' => 1599.00, 'stock' => 20, 'image' => 'products/sony-wf-c700n.jpg', 'status' => 'active', 'category_id' => $categoryIds['audio'], 'brand_id' => $brandIds['sony']],
            ['name' => 'Samsung Galaxy A55', 'slug' => 'samsung-galaxy-a55', 'description' => 'Teléfono inteligente con pantalla Super AMOLED.', 'price' => 8499.00, 'price2' => null, 'stock' => 9, 'image' => 'products/samsung-galaxy-a55.jpg', 'status' => 'active', 'category_id' => $categoryIds['telefonos'], 'brand_id' => $brandIds['samsung']],
        ];

        foreach ($products as $attributes) {
            Product::updateOrCreate(['slug' => $attributes['slug']], $attributes);
        }

        User::updateOrCreate(
            ['email' => 'cliente.demo@compraventa.local'],
            [
                'name' => 'Cliente Demo',
                'password' => Hash::make('Demo1234!'),
                'phone' => '5551234567',
                'role' => 'customer',
                'address' => 'Colonia Centro, Ciudad de México',
            ]
        );
    }
}
