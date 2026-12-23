<?php

/*
 * API routes (SPEC.md, section 5).
 *
 * Laravel adds "/api" in front of every route in this file, so these are
 * reachable at GET /api/employees and GET /api/employees/summary.
 * This file is registered in bootstrap/app.php.
 *
 * Both routes are read-only (GET). Names (->name()) let code and tests refer
 * to a route without repeating its URL.
 */

use App\Http\Controllers\EmployeeController;
use Illuminate\Support\Facades\Route;

Route::get('/employees', [EmployeeController::class, 'index'])
    ->name('employees.index');

Route::get('/employees/summary', [EmployeeController::class, 'summary'])
    ->name('employees.summary');
