<?php

namespace App\Http\Requests;

use App\Enums\EmployeeStatus;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * Checks the query parameters of GET /api/employees (SPEC.md, section 5.1)
 * BEFORE the controller runs.
 *
 * Why a FormRequest class?
 * - The controller stays short: it only receives values that are already valid.
 * - Bad input (for example ?status=retired or ?sort=salary) is rejected with
 *   a clear 422 error instead of causing a wrong or broken query.
 * - Only "name" and "joining_date" can reach ORDER BY, so a caller can never
 *   sort by (or probe) any other column.
 *
 * The small helper methods below give the controller clean values with
 * defaults already applied.
 */
class ListEmployeesRequest extends FormRequest
{
    /** The columns a caller may sort by. */
    public const SORT_COLUMNS = ['name', 'joining_date'];

    /** Employees per page when the caller does not say (the app's page size). */
    public const PER_PAGE_DEFAULT = 10;

    /** The most a caller may ask for at once, so one request stays small. */
    public const PER_PAGE_MAX = 50;

    /** The API is public and read-only (SPEC.md, section 2), so anyone may call it. */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Every parameter is optional ("nullable").
     *
     * @return array<string, array<int, mixed>>
     */
    public function rules(): array
    {
        return [
            'search' => ['nullable', 'string', 'max:100'],
            'status' => ['nullable', Rule::enum(EmployeeStatus::class)],
            'department' => ['nullable', 'string', 'max:100'],
            'sort' => ['nullable', Rule::in(self::SORT_COLUMNS)],
            'direction' => ['nullable', Rule::in(['asc', 'desc'])],
            // "page" is read by Laravel's paginate(); it is checked here so
            // ?page=abc or ?page=0 get a clear 422 instead of being guessed.
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:'.self::PER_PAGE_MAX],
        ];
    }

    /** The search text without spaces at the start or end ("" when not given). */
    public function searchTerm(): string
    {
        return $this->string('search')->trim()->toString();
    }

    /** The status filter, or "all" when not given. */
    public function status(): EmployeeStatus
    {
        return $this->enum('status', EmployeeStatus::class) ?? EmployeeStatus::All;
    }

    /** The department filter, or null when not given. */
    public function department(): ?string
    {
        $department = $this->string('department')->trim()->toString();

        return $department === '' ? null : $department;
    }

    /** The sort column, "name" by default. */
    public function sortColumn(): string
    {
        return $this->input('sort') ?? 'name';
    }

    /** The sort direction, "asc" (A to Z, oldest date first) by default. */
    public function sortDirection(): string
    {
        return $this->input('direction') ?? 'asc';
    }

    /** How many employees one page holds, 10 by default. */
    public function perPage(): int
    {
        return $this->integer('per_page', self::PER_PAGE_DEFAULT);
    }
}
