<?php

namespace App\Http\Controllers;

use App\Http\Requests\ListEmployeesRequest;
use App\Http\Resources\EmployeeResource;
use App\Models\Employee;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/**
 * Handles the employee API endpoints (SPEC.md, section 5).
 *
 * Kept thin on purpose. Each class has one job:
 *   - ListEmployeesRequest checks the query parameters.
 *   - The Employee model holds the business rule and the query scopes.
 *   - EmployeeResource decides the JSON shape.
 * The controller only connects them.
 */
class EmployeeController extends Controller
{
    /**
     * GET /api/employees
     * Example: /api/employees?search=priya&status=highlighted&sort=joining_date&page=2
     *
     * The list comes in pages of 10 (SPEC.md, section 5.1): the app loads the
     * first page quickly and asks for the next one only when the user
     * scrolls down, so a big team never has to be downloaded all at once.
     *
     * Laravel validates the request BEFORE this method runs; if a parameter
     * is invalid, the caller gets a 422 error and this code never runs.
     */
    public function index(ListEmployeesRequest $request): AnonymousResourceCollection
    {
        // Each scope adds one part of the WHERE / ORDER BY clause.
        // A filter that was not given adds nothing.
        $employees = Employee::query()
            ->search($request->searchTerm())
            ->withStatus($request->status())
            ->inDepartment($request->department())
            ->sortedBy($request->sortColumn(), $request->sortDirection())
            // paginate() adds LIMIT/OFFSET for the requested ?page and also
            // counts the matching rows, so the app knows when to stop.
            // withQueryString() keeps the filters in the next-page links.
            ->paginate($request->perPage())
            ->withQueryString();

        // collection() turns every employee into JSON. For a page it returns
        // { "data": [ ... ], "links": { ... }, "meta": { ... } }, where meta
        // holds current_page, last_page and total.
        return EmployeeResource::collection($employees);
    }

    /**
     * GET /api/employees/summary
     * Numbers for the overview tiles. Always counts the WHOLE team, so the
     * tiles do not change when the user filters the list.
     *
     * Each number is a COUNT done by the database, so no employee rows are
     * loaded into PHP memory.
     */
    public function summary(): JsonResponse
    {
        return response()->json([
            'data' => [
                'total' => Employee::query()->count(),
                'active' => Employee::query()->where('is_active', true)->count(),
                'inactive' => Employee::query()->where('is_active', false)->count(),
                'highlighted' => Employee::query()->highlighted()->count(),
                // Sent so the app can say "more than 5 years" without
                // hard-coding the number in two places.
                'highlight_after_years' => Employee::HIGHLIGHT_AFTER_YEARS,
                // Every department once, A to Z, for the department dropdown.
                'departments' => Employee::query()
                    ->distinct()
                    ->orderBy('department')
                    ->pluck('department'),
            ],
        ]);
    }
}
