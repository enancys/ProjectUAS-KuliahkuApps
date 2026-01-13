<?php

use App\Http\Controllers\Api\ApiAuthController;
use App\Http\Controllers\Api\ApiCoursesController;
use App\Http\Controllers\Api\ApiMaterialController;
use App\Http\Controllers\Api\ApiMenuController;
use App\Http\Controllers\Api\ApiScheduleController;
use App\Http\Controllers\Api\ApiTaskController;
use App\Http\Controllers\Api\ApiUserController;
use Illuminate\Support\Facades\Route;

Route::get('/test', function () {
    return response()->json(['message' => 'API berjalan']);
});

/*
|--------------------------------------------------------------------------
| USERS API
|--------------------------------------------------------------------------
| 
*/
Route::apiResource('/users', ApiUserController::class);
/*
|--------------------------------------------------------------------------
| COURSES API
|--------------------------------------------------------------------------
| 
*/
Route::middleware('auth:sanctum')->group(function () {
    Route::apiResource('courses', ApiCoursesController::class);
});


/*
|--------------------------------------------------------------------------
| MATERIAL API
|--------------------------------------------------------------------------
| 
*/
Route::middleware('auth:sanctum')->group(function () {
    Route::get('materials/my-materials', [ApiMaterialController::class, 'myMaterials']);
    Route::post('/materials/{id}/enroll', [ApiMaterialController::class, 'enroll']);
    Route::delete('/materials/{id}/unenroll', [ApiMaterialController::class, 'unenroll']);
    Route::apiResource('/materials', ApiMaterialController::class);
});


/*
|--------------------------------------------------------------------------
| SCHEDULE API
|--------------------------------------------------------------------------
| 
*/

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/schedules/near', [ApiScheduleController::class, 'near']);
    Route::apiResource('/schedules', ApiScheduleController::class);

});

/*
|--------------------------------------------------------------------------
| TASK API
|--------------------------------------------------------------------------
| 
*/
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/tasks/near-deadline', [ApiTaskController::class, 'nearDeadline']);
    Route::apiResource('/tasks', ApiTaskController::class);
});

/*
|--------------------------------------------------------------------------
| AUTH API
|--------------------------------------------------------------------------
| 
*/
Route::post('/login', [ApiAuthController::class, 'login']);
Route::post('/register', [ApiAuthController::class, 'register']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [ApiAuthController::class, 'logout']);
    Route::get('/me', [ApiUserController::class, 'profile']);
});

/*
|--------------------------------------------------------------------------
| MENU API
|--------------------------------------------------------------------------
| 
*/

Route::middleware('auth:sanctum')->group(function () {
    Route::apiResource('/menus', ApiMenuController::class);

});