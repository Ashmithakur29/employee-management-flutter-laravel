<?php

namespace Database\Factories;

use App\Models\Employee;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * Makes fake employees for automated tests.
 *
 * A test can say Employee::factory()->create(['joining_date' => '2019-01-01'])
 * and only set the fields it cares about; the factory fills in the rest.
 *
 * @extends Factory<Employee>
 */
class EmployeeFactory extends Factory
{
    /**
     * Default values for a fake employee.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'name' => fake()->name(),
            'email' => fake()->unique()->safeEmail(),
            'job_title' => fake()->randomElement(['Stylist', 'Senior Stylist', 'Receptionist', 'Spa Therapist']),
            'department' => fake()->randomElement(['Hair', 'Spa', 'Front Desk', 'Management']),
            'joining_date' => fake()->dateTimeBetween('-10 years', 'now')->format('Y-m-d'),
            'is_active' => true,
        ];
    }

    /**
     * An employee who has left the organization.
     * Usage: Employee::factory()->inactive()->create();
     */
    public function inactive(): static
    {
        return $this->state(fn (array $attributes) => [
            'is_active' => false,
        ]);
    }
}
