<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\API\AuthController;
use App\Http\Controllers\API\CategoryController;
use App\Http\Controllers\API\RoleController;
use App\Http\Controllers\API\TipoDocumentoController;
use App\Http\Controllers\API\UserController;

Route::post('/login',[AuthController::class, 'login']);

Route::middleware('auth:sanctum')->post('/logout', [AuthController::class, 'logout']);

Route::middleware('auth:sanctum')->group(function (){
    Route::apiResource('categories',CategoryController::class);
    Route::apiResource('roles',RoleController::class);
    Route::apiResource('tipodocumento',TipoDocumentoController::class);
    Route::apiResource('users',UserController::class);
});

Route::middleware(['auth:sanctum'])->get('/user', function (Request $request) {
    return $request->user();
});
