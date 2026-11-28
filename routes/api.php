<?php

use App\Http\Controllers\Api\CampaignController;
use App\Http\Controllers\Api\CategoryController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::middleware('auth:sanctum')->get('/user', function (Request $request) {
    return $request->user();
});

// Endpoint publik (tanpa login)
Route::get('/categories', [CategoryController::class, 'index']);
Route::get('/campaigns', [CampaignController::class, 'index']);
Route::get('/campaigns/{id}', [CampaignController::class, 'show'])->where('id', '[0-9]+');
Route::get('/campaigns/{id}/penggunaan-dana', [CampaignController::class, 'penggunaanDana'])->where('id', '[0-9]+');
