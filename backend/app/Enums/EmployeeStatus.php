<?php

namespace App\Enums;

/**
 * The values allowed in the "status" filter of GET /api/employees
 * (SPEC.md, section 5.1).
 *
 * Why an enum instead of plain strings?
 * - The list of allowed values is written in ONE place.
 * - Validation can use it directly: Rule::enum(EmployeeStatus::class).
 * - A typo like 'actve' is caught by PHP, not silently ignored.
 */
enum EmployeeStatus: string
{
    /** Everyone (the default). */
    case All = 'all';

    /** Employees who still work here. */
    case Active = 'active';

    /** Employees who have left. */
    case Inactive = 'inactive';

    /** Active AND more than 5 years: the green ones. */
    case Highlighted = 'highlighted';
}
