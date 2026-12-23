<?php

namespace App\Models;

use App\Enums\EmployeeStatus;
use Carbon\CarbonInterface;
use Database\Factories\EmployeeFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Scope;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

/**
 * One row of the "employees" table.
 *
 * The business rule of the exercise lives in this class, so it is written
 * once and reused by the API, the filters and the tests:
 *   - isHighlighted()   checks ONE employee that is already loaded (PHP).
 *   - highlighted()     finds the highlighted employees in the DATABASE (SQL).
 * Both use the same highlightCutoffDate(), so they can never disagree.
 *
 * #[Fillable] lists the columns that may be filled in one go, for example by
 * Employee::create([...]). Any other column (like "id") is protected.
 */
#[Fillable(['name', 'email', 'job_title', 'department', 'joining_date', 'is_active'])]
class Employee extends Model
{
    /** @use HasFactory<EmployeeFactory> */
    use HasFactory;

    /**
     * An employee needs MORE than this many years to be highlighted.
     * Kept as a named constant instead of a "magic number" 5 in the code.
     */
    public const HIGHLIGHT_AFTER_YEARS = 5;

    /**
     * Tells Laravel how to convert database values into PHP values.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            // Text from the database ("2018-04-12") becomes a Carbon date
            // object, so we can do date maths like subYears().
            'joining_date' => 'date',
            // MySQL stores booleans as 0 or 1; this turns them into false/true.
            'is_active' => 'boolean',
        ];
    }

    // ---------------------------------------------------------------------
    // The business rule (SPEC.md, section 4)
    // ---------------------------------------------------------------------

    /**
     * The date exactly 5 years before today.
     * Anyone who joined BEFORE this date has more than 5 years of service.
     *
     * Shared by isHighlighted() and the highlighted() query scope, so the
     * PHP check and the SQL filter can never use different dates.
     */
    public static function highlightCutoffDate(): CarbonInterface
    {
        return today()->subYears(self::HIGHLIGHT_AFTER_YEARS);
    }

    /**
     * The rule of the exercise: the employee is active AND has been with us
     * for MORE than 5 years.
     *
     * "More than 5 years" means the joining date is BEFORE the cut-off date.
     * Someone who joined exactly 5 years ago today is not highlighted yet;
     * from tomorrow on, they are (SPEC.md, cases E and F).
     */
    public function isHighlighted(): bool
    {
        return $this->is_active
            && $this->joining_date->lessThan(self::highlightCutoffDate());
    }

    /**
     * Completed full years with the organization.
     * Example: 8 years and 3 months gives 8.
     */
    public function yearsOfService(): int
    {
        // diffInYears() can return a fraction (8.25); (int) keeps only the
        // completed years.
        return (int) $this->joining_date->diffInYears(today());
    }

    // ---------------------------------------------------------------------
    // Query scopes: reusable pieces of a database query.
    //
    // A method marked #[Scope] can be chained on a query, for example:
    //   Employee::query()->highlighted()->get();
    // Laravel passes the query in as $query; we only add conditions to it.
    // ---------------------------------------------------------------------

    /**
     * Only employees who are active AND joined before the cut-off date.
     * This is the same rule as isHighlighted(), written as SQL.
     */
    #[Scope]
    protected function highlighted(Builder $query): void
    {
        $query->where('is_active', true)
            ->where('joining_date', '<', self::highlightCutoffDate()->toDateString());
    }

    /**
     * Filter by the "status" value from the API (all, active, inactive,
     * highlighted).
     */
    #[Scope]
    protected function withStatus(Builder $query, EmployeeStatus $status): void
    {
        match ($status) {
            EmployeeStatus::All => null, // no condition: everyone
            EmployeeStatus::Active => $query->where('is_active', true),
            EmployeeStatus::Inactive => $query->where('is_active', false),
            EmployeeStatus::Highlighted => $query->highlighted(),
        };
    }

    /**
     * Case-insensitive text search in name, email, job title and department.
     * An empty search term adds no condition.
     */
    #[Scope]
    protected function search(Builder $query, ?string $term): void
    {
        if ($term === null || $term === '') {
            return;
        }

        $pattern = '%'.$term.'%'; // % means "any text", so this is "contains"

        // The ORs are wrapped in brackets: ( name LIKE ? OR email LIKE ? ... ),
        // so they do not mix with the other filters' AND conditions.
        $query->where(function (Builder $query) use ($pattern) {
            $query->whereLike('name', $pattern)
                ->orWhereLike('email', $pattern)
                ->orWhereLike('job_title', $pattern)
                ->orWhereLike('department', $pattern);
        });
    }

    /**
     * Only employees of one department. No department adds no condition.
     */
    #[Scope]
    protected function inDepartment(Builder $query, ?string $department): void
    {
        if ($department !== null && $department !== '') {
            $query->where('department', $department);
        }
    }

    /**
     * Sort by "name" or "joining_date", "asc" or "desc".
     *
     * Ties are broken by name and then id, so the order is always the same
     * (two people can join on the same day). The column name is safe here
     * because ListEmployeesRequest only allows "name" or "joining_date".
     */
    #[Scope]
    protected function sortedBy(Builder $query, string $column, string $direction): void
    {
        $query->orderBy($column, $direction)
            ->when($column !== 'name', fn (Builder $query) => $query->orderBy('name'))
            ->orderBy('id');
    }
}
