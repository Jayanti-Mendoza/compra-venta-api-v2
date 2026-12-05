<?php

namespace App\Http\Requests\Api\Auth;

use Illuminate\Foundation\Http\FormRequest;

class RegisterRequest extends FormRequest
{
    /*
    |--------------------------------------------------------------------------
    | Autorización del request
    |--------------------------------------------------------------------------
    |
    | Como este endpoint es público, permitimos que cualquier usuario
    | pueda enviar la solicitud de registro.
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
    | name:
    | Nombre completo del cliente.
    |
    | email:
    | Debe ser válido; la duplicidad se responde como conflicto HTTP 409.
    |
    | password:
    | Debe confirmarse con password_confirmation.
    |
    | phone:
    | Opcional para el MVP.
    |
    | address:
    | Opcional, porque luego tendremos direcciones de envío separadas.
    |
    */

    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
            'phone' => ['nullable', 'string', 'max:20'],
            'address' => ['nullable', 'string'],
        ];
    }

    /*
    |--------------------------------------------------------------------------
    | Mensajes personalizados
    |--------------------------------------------------------------------------
    |
    | Estos mensajes permiten devolver errores más claros al frontend.
    |
    */

    public function messages(): array
    {
        return [
            'name.required' => 'El nombre es obligatorio.',
            'email.required' => 'El correo electrónico es obligatorio.',
            'email.email' => 'El correo electrónico no tiene un formato válido.',
            'password.required' => 'La contraseña es obligatoria.',
            'password.min' => 'La contraseña debe tener al menos 8 caracteres.',
            'password.confirmed' => 'La confirmación de contraseña no coincide.',
        ];
    }
}
