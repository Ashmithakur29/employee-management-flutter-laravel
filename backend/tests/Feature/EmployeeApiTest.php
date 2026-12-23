<?php

namespace Tests\Feature;

use App\Models\Employee;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Tests\TestCase;

/**
 * Tests the basic behaviour of GET /api/employees (SPEC.md, section 5.1):
 * the JSON format, the values and the default sorting.
 * Filters are tested in EmployeeFiltersTest.
 *
 * RefreshDatabase gives every test an empty database. phpunit.xml points
 * tests to an in-memory SQLite database, so the tests need no MySQL server.
 */
class EmployeeApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        // Freeze "today" so years_of_service and is_highlighted are predictable.
        $this->travelTo(Carbon::parse('2026-06-15 10:00:00'));
    }

    public function test_it_returns_every_employee_in_the_agreed_json_format(): void
    {
        Employee::factory()->count(3)->create();

        $this->getJson('/api/employees')
            ->assertOk()
            ->assertJsonCount(3, 'data')
            ->assertJsonStructure([
                'data' => [
                    '*' => [
                        'id',
                        'name',
                        'email',
                        'job_title',
                        'department',
                        'joining_date',
                        'is_active',
                        'years_of_service',
                        'is_highlighted',
                    ],
                ],
            ]);
    }

    public function test_only_active_employees_with_more_than_5_years_are_highlighted(): void
    {
        Employee::factory()->create(['name' => 'A Long Active', 'joining_date' => '2019-01-01']);
        Employee::factory()->create(['name' => 'B New Active', 'joining_date' => '2024-01-01']);
        Employee::factory()->inactive()->create(['name' => 'C Long Inactive', 'joining_date' => '2015-01-01']);
        Employee::factory()->create(['name' => 'D Exactly Five', 'joining_date' => '2021-06-15']);
        Employee::factory()->create(['name' => 'E Five And A Day', 'joining_date' => '2021-06-14']);

        // Names start with A to E, so the sorted order is known.
        $this->getJson('/api/employees')
            ->assertOk()
            ->assertJsonPath('data.0.is_highlighted', true)
            ->assertJsonPath('data.1.is_highlighted', false)
            ->assertJsonPath('data.2.is_highlighted', false)
            ->assertJsonPath('data.3.is_highlighted', false)
            ->assertJsonPath('data.4.is_highlighted', true);
    }
}
