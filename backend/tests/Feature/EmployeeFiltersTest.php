<?php

namespace Tests\Feature;

use App\Models\Employee;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Tests\TestCase;

/**
 * Tests search, filters, sorting and validation of GET /api/employees
 * (SPEC.md, section 5.1).
 *
 * Every test starts from the same five employees (made in setUp), so each
 * expected result can be checked by eye.
 */
class EmployeeFiltersTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->travelTo(Carbon::parse('2026-06-15 10:00:00'));

        // name, email, job title, department, joining date, active?
        $rows = [
            ['Priya Sharma', 'priya@example.com', 'Salon Manager', 'Management', '2017-04-01', true],  // highlighted
            ['Karan Malhotra', 'karan@example.com', 'Stylist', 'Hair', '2022-01-10', true],           // active, new
            ['Vikram Singh', 'vikram@example.com', 'Senior Stylist', 'Hair', '2016-08-20', false],    // inactive, long
            ['Ananya Iyer', 'ananya@example.com', 'Spa Therapist', 'Spa', '2019-11-05', true],        // highlighted
            ['Neha Gupta', 'neha@example.com', 'Makeup Artist', 'Beauty', '2021-06-15', true],        // exactly 5 years
        ];

        foreach ($rows as [$name, $email, $jobTitle, $department, $joiningDate, $isActive]) {
            Employee::factory()->create([
                'name' => $name,
                'email' => $email,
                'job_title' => $jobTitle,
                'department' => $department,
                'joining_date' => $joiningDate,
                'is_active' => $isActive,
            ]);
        }
    }

    /**
     * Calls the API with the given query parameters and returns the names
     * in the order the API sent them.
     *
     * @param  array<string, string>  $query
     * @return array<int, string>
     */
    private function namesFor(array $query): array
    {
        return $this->getJson(route('employees.index', $query))
            ->assertOk()
            ->json('data.*.name');
    }

    // --- Search ---------------------------------------------------------

    public function test_search_matches_part_of_a_name_ignoring_case(): void
    {
        $this->assertSame(['Priya Sharma'], $this->namesFor(['search' => 'PRIYA']));
    }

    // --- Status ---------------------------------------------------------

    public function test_status_highlighted_returns_only_the_green_employees(): void
    {
        // Not Vikram (inactive) and not Neha (exactly 5 years).
        $this->assertSame(['Ananya Iyer', 'Priya Sharma'], $this->namesFor(['status' => 'highlighted']));
    }

    // --- Department -----------------------------------------------------

    // --- Sorting --------------------------------------------------------

    // --- Combined -------------------------------------------------------

    // --- Validation -----------------------------------------------------

    public function test_an_unknown_status_is_rejected_with_422(): void
    {
        $this->getJson(route('employees.index', ['status' => 'retired']))
            ->assertUnprocessable()
            ->assertJsonValidationErrors('status');
    }
}
