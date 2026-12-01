<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;
    /**
     * Nombre real de la tabla en la base de datos
     */
    protected $table = 'users';

    /** Desactivar timestamps automáticos de Eloquent porque se usan columnas BIGINT (created_at / update_at). */
    public $timestamps = false;

    /**
     * The attributes that are mass assignable.
     *
     * @var array<int, string>
     */
    protected $fillable = [
        'name',
        'email',
        'password',
        'phone',
        'adress',
        'photo',
        'role_id',
        'created_at',
        'update_at',
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var array<int, string>
     */
    protected $hidden = [
        'password',
        'remember_token',
    ];

    /**
     * The attributes that should be cast.
     *
     * @var array<string, string>
     */
    protected $casts = [
        'email_verified_at' => 'datetime',
        'password' => 'hashed',
    ];
    public function role()
    /**
     * Relación: un usuario pertenece a un rol
     */
    {
        return $this->belongsTo(Role::class, 'role_id');
    }
    /**
     * Relación: un usuario puede tener muchas compras
     */
    public function purchases()
    {
        return $this->hasMany(Purchase::class, 'user_id');
    }
    /**
     * Relación: un usuario puede tener muchos registros de inventarios
     */
    public function inventories()
    {
        return $this->hasMany(Inventory::class, 'user_id');
    }
    /**Relacion un usuario pueede tener muchas transacciones */
    public function transactions()
    {
        return $this->hasMany(Transaction::class, 'user_id');
    }
}
