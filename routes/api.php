2<?php

use App\Http\Controllers\Api\AuthApiController;
use App\Http\Controllers\Api\CampaignController;
use App\Http\Controllers\Api\CampaignReportController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\DonationController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

// Autentikasi API (donatur, operator, admin)
Route::post('/register', [AuthApiController::class, 'register']);
Route::post('/login', [AuthApiController::class, 'login']);
Route::post('/forgot-password', [AuthApiController::class, 'forgotPassword']);
Route::post('/verify-otp', [AuthApiController::class, 'verifyOtp']);
Route::post('/reset-password', [AuthApiController::class, 'resetPassword']);

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/user', function (Request $request) {
        return $request->user();
    });
    Route::get('/me', [AuthApiController::class, 'me']);
    Route::match(['post', 'put', 'patch'], '/profile', [AuthApiController::class, 'updateProfile']);
    Route::get('/celengan', [DonationController::class, 'celengan']);
    Route::post('/campaigns/{id}/report', [CampaignReportController::class, 'store'])->where('id', '[0-9]+');
    Route::get('/my-reports', [CampaignReportController::class, 'myReports']);
    Route::post('/logout', [AuthApiController::class, 'logout']);
});

// Endpoint publik (tanpa login)
Route::get('/report-reasons', [CampaignReportController::class, 'reasons']);
Route::get('/categories', [CategoryController::class, 'index']);
Route::get('/campaigns', [CampaignController::class, 'index']);
Route::get('/campaigns/{id}', [CampaignController::class, 'show'])->where('id', '[0-9]+');
Route::get('/campaigns/{id}/penggunaan-dana', [CampaignController::class, 'penggunaanDana'])->where('id', '[0-9]+');
Route::post('/donations', [DonationController::class, 'store']);
Route::post('/donations/{id}/confirm', [DonationController::class, 'confirm'])->where('id', '[0-9]+');
