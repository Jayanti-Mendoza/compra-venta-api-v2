<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasColumn('categories', 'slug')) {
            Schema::table('categories', function (Blueprint $table) {
                $table->string('slug')->nullable()->after('name');
            });

            $usedSlugs = [];
            foreach (DB::table('categories')->orderBy('id')->get(['id', 'name']) as $category) {
                $baseSlug = Str::slug($category->name) ?: 'categoria';
                $slug = $baseSlug;
                if (isset($usedSlugs[$slug])) {
                    $slug .= '-' . $category->id;
                }
                $usedSlugs[$slug] = true;
                DB::table('categories')->where('id', $category->id)->update(['slug' => $slug]);
            }

            Schema::table('categories', function (Blueprint $table) {
                $table->string('slug')->nullable(false)->change();
                $table->unique('slug');
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasColumn('categories', 'slug')) {
            Schema::table('categories', function (Blueprint $table) {
                $table->dropUnique(['slug']);
                $table->dropColumn('slug');
            });
        }
    }
};
