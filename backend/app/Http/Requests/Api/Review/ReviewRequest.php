<?php

namespace App\Http\Requests\Api\Review;

use Illuminate\Foundation\Http\FormRequest;

class ReviewRequest extends FormRequest
{
    /*
    |--------------------------------------------------------------------------
    | Autorización
    |--------------------------------------------------------------------------
    |
    | Este request se usará en rutas privadas protegidas con auth:sanctum.
    | El usuario autenticado podrá crear o editar sus propias reseñas.
    |
    */

    public function authorize(): bool
    {
        return true;
    }

    /*
    |--------------------------------------------------------------------------
    | Reglas de validación
    |--------------------------------------------------------------------------
    |
    | rating:
    | Calificación obligatoria entre 1 y 5.
    |
    | comment:
    | Comentario opcional. Se limita a 2000 caracteres para evitar textos
    | demasiado largos o abuso del formulario.
    |
    */

    public function rules(): array
    {
        return [
            'rating' => ['required', 'integer', 'min:1', 'max:5'],
            'comment' => ['nullable', 'string', 'max:2000'],
        ];
    }

    public function messages(): array
    {
        return [
            'rating.required' => 'La calificación es obligatoria.',
            'rating.integer' => 'La calificación debe ser un número entero.',
            'rating.min' => 'La calificación mínima es 1.',
            'rating.max' => 'La calificación máxima es 5.',
            'comment.string' => 'El comentario debe ser texto.',
            'comment.max' => 'El comentario no debe superar los 2000 caracteres.',
        ];
    }
}
