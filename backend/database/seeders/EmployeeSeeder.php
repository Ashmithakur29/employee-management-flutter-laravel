<?php

namespace Database\Seeders;

use App\Models\Employee;
use Illuminate\Database\Seeder;

/**
 * Fills the employees table with 30 sample employees for the demo.
 *
 * Why the list is written by hand (and not random fake data):
 * the demo must show EVERY case of the highlight rule, every time, and the
 * README can then say exactly what a reviewer will see (11 green out of 30).
 *
 * Why the dates are relative (e.g. "9 years 2 months ago") and not fixed:
 * the rule depends on TODAY's date. With relative dates, the demo shows the
 * same result whenever someone runs it.
 *
 * Job titles and departments fit a salon / spa business.
 */
class EmployeeSeeder extends Seeder
{
    public function run(): void
    {
        // Small helper: the date that was $years years, $months months and
        // $days days ago, as "YYYY-MM-DD".
        // subYears() is the same call the rule uses, so "exactly 5 years ago"
        // here always matches the rule's cut-off date (case E).
        // subMonthsNoOverflow() avoids surprises like "31 Feb" becoming 3 Mar.
        $joined = fn (int $years, int $months = 0, int $days = 0): string => today()
            ->subYears($years)
            ->subMonthsNoOverflow($months)
            ->subDays($days)
            ->toDateString();

        $employees = [
            // Case A: active AND more than 5 years -> highlighted GREEN (10).
            ['Priya Sharma', 'Salon Manager', 'Management', $joined(9, 2), true],
            ['Mohammed Al Farsi', 'Senior Stylist', 'Hair', $joined(7), true],
            ['Ananya Iyer', 'Spa Therapist', 'Spa', $joined(6, 5), true],
            ['Rohit Verma', 'Accountant', 'Finance', $joined(5, 3), true],
            ['Lakshmi Menon', 'Head of Spa', 'Spa', $joined(11, 4), true],
            ['Daniel Fernandes', 'Creative Director', 'Hair', $joined(8, 7), true],
            ['Sana Qureshi', 'Senior Nail Artist', 'Beauty', $joined(6), true],
            ['Harpreet Kaur', 'Operations Lead', 'Management', $joined(10, 1), true],
            ['Imran Sheikh', 'Master Barber', 'Hair', $joined(5, 8), true],
            ['Kavya Reddy', 'Brand Manager', 'Marketing', $joined(5, 1), true],

            // Case F (edge): 5 years and 1 day -> just turned GREEN (1).
            ['Nikhil Bose', 'Front Desk Supervisor', 'Front Desk', $joined(5, 0, 1), true],

            // Case B: active but 5 years or less -> not highlighted (12).
            ['Sneha Kapoor', 'Receptionist', 'Front Desk', $joined(2), true],
            ['Karan Malhotra', 'Stylist', 'Hair', $joined(4, 11), true],
            ['Fatima Khan', 'Nail Technician', 'Beauty', $joined(0, 6), true],
            ['Aditya Rao', 'Marketing Executive', 'Marketing', $joined(1, 4), true],
            ['Riya Desai', 'Junior Stylist', 'Hair', $joined(0, 2), true],
            ['Zoya Mirza', 'Bridal Makeup Artist', 'Beauty', $joined(3, 6), true],
            ['Arnav Joshi', 'Massage Therapist', 'Spa', $joined(2, 9), true],
            ['Pooja Pillai', 'Social Media Manager', 'Marketing', $joined(1), true],
            ['Siddharth Jain', 'Finance Executive', 'Finance', $joined(3, 2), true],
            ['Tanvi Kulkarni', 'Skin Specialist', 'Spa', $joined(4, 6), true],
            ['Rahul Chatterjee', 'Guest Relations Executive', 'Front Desk', $joined(0, 9), true],
            ['Divya Saxena', 'Color Specialist', 'Hair', $joined(4), true],

            // Case E (edge): exactly 5 years on the day the seeder runs.
            // "More than 5 years" is not met yet, so not green today (1).
            ['Neha Gupta', 'Makeup Artist', 'Beauty', $joined(5), true],

            // Case C: more than 5 years but NOT active -> not highlighted (3).
            ['Vikram Singh', 'Senior Stylist', 'Hair', $joined(8), false],
            ['Meera Nair', 'Spa Manager', 'Spa', $joined(6, 1), false],
            ['Gaurav Sethi', 'Assistant Manager', 'Management', $joined(12), false],

            // Case D: not active and less than 5 years -> not highlighted (3).
            ['Arjun Mehta', 'Receptionist', 'Front Desk', $joined(3), false],
            ['Ishita Banerjee', 'Nail Technician', 'Beauty', $joined(1, 7), false],
            ['Kabir Anand', 'Digital Marketer', 'Marketing', $joined(2, 3), false],
        ];

        foreach ($employees as [$name, $jobTitle, $department, $joiningDate, $isActive]) {
            // updateOrCreate (instead of create) means running the seeder
            // twice updates the same rows instead of failing on duplicate emails.
            Employee::updateOrCreate(
                ['email' => $this->emailFor($name)],
                [
                    'name' => $name,
                    'job_title' => $jobTitle,
                    'department' => $department,
                    'joining_date' => $joiningDate,
                    'is_active' => $isActive,
                ],
            );
        }
    }

    /**
     * "Priya Sharma" -> "priya.sharma@example.com".
     * example.com is reserved for examples, so these are never real addresses.
     */
    private function emailFor(string $name): string
    {
        return str($name)->lower()->replace(' ', '.')->append('@example.com')->toString();
    }
}
