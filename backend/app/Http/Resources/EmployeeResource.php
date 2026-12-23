<?php

namespace App\Http\Resources;

use App\Models\Employee;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Decides exactly what JSON the API sends for one employee (SPEC.md, section 5.1).
 *
 * Why a Resource instead of returning the model directly?
 * - The JSON format is written in ONE place and cannot change by accident
 *   when a new column is added to the table.
 * - We can add calculated fields (years_of_service, is_highlighted).
 * - We control formats, e.g. dates are always "YYYY-MM-DD".
 *
 * @mixin Employee
 */
class EmployeeResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'email' => $this->email,
            'job_title' => $this->job_title,
            'department' => $this->department,
            'joining_date' => $this->joining_date->toDateString(), // e.g. "2018-04-12"
            'is_active' => $this->is_active,
            // Calculated by the Employee model, not stored in the database.
            'years_of_service' => $this->yearsOfService(),
            'is_highlighted' => $this->isHighlighted(),
        ];
    }
}
