<?php

namespace Tests\Unit;

use App\Models\Employee;
use Illuminate\Support\Carbon;
use Tests\TestCase;

/**
 * Tests the business rule in the Employee model (SPEC.md, section 4).
 *
 * "Today" is frozen at 15 June 2026, so the results never depend on the day
 * the tests are run. No database is needed: the employees are only built in
 * memory, never saved.
 */
class EmployeeHighlightRuleTest extends TestCase
{
    protected function setUp(): void
    {
        parent::setUp();

        // Freeze time: from now on, today() is 15 June 2026.
        $this->travelTo(Carbon::parse('2026-06-15 10:00:00'));
    }

    /** Builds an employee in memory with only the fields the rule uses. */
    private function employee(string $joiningDate, bool $isActive = true): Employee
    {
        return new Employee([
            'joining_date' => $joiningDate,
            'is_active' => $isActive,
        ]);
    }

    public function test_case_a_active_and_more_than_5_years_is_highlighted(): void
    {
        $this->assertTrue($this->employee('2019-03-10')->isHighlighted());
    }

    public function test_case_b_active_but_less_than_5_years_is_not_highlighted(): void
    {
        $this->assertFalse($this->employee('2023-01-01')->isHighlighted());
    }

    public function test_case_c_inactive_with_more_than_5_years_is_not_highlighted(): void
    {
        $this->assertFalse($this->employee('2015-01-01', isActive: false)->isHighlighted());
    }

    public function test_case_d_inactive_with_less_than_5_years_is_not_highlighted(): void
    {
        $this->assertFalse($this->employee('2024-01-01', isActive: false)->isHighlighted());
    }

    public function test_case_e_exactly_5_years_today_is_not_highlighted(): void
    {
        // Joined 15 June 2021: exactly 5 years, which is not MORE than 5.
        $this->assertFalse($this->employee('2021-06-15')->isHighlighted());
    }

    public function test_case_f_5_years_and_1_day_is_highlighted(): void
    {
        // Joined 14 June 2021: 5 years and 1 day.
        $this->assertTrue($this->employee('2021-06-14')->isHighlighted());
    }
}
