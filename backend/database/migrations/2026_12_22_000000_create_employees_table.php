<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Creates the "employees" table (SPEC.md, section 3).
 *
 * A migration is a version-controlled description of a table. Anyone who
 * runs "php artisan migrate" gets exactly the same table, so nobody has to
 * create tables by hand in MySQL.
 */
return new class extends Migration
{
    /**
     * Runs on "php artisan migrate": creates the table.
     */
    public function up(): void
    {
        Schema::create('employees', function (Blueprint $table) {
            $table->id();                                   // auto-increment primary key
            $table->string('name');
            $table->string('email')->unique();              // two employees cannot share an email
            $table->string('job_title');
            $table->string('department');
            $table->date('joining_date');                   // date only, no time needed
            $table->boolean('is_active')->default(true);    // new employees are active
            $table->timestamps();                           // created_at and updated_at
        });
    }

    /**
     * Runs on "php artisan migrate:rollback": removes the table again.
     */
    public function down(): void
    {
        Schema::dropIfExists('employees');
    }
};
