<?php

namespace Database\Factories;

use App\Modules\AI\Infrastructure\Models\ValidationReview;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<ValidationReview>
 */
class ValidationReviewFactory extends Factory
{
    protected $model = ValidationReview::class;

    public function definition(): array
    {
        return [
            'engine_verdict'    => fake()->randomElement(['passed', 'failed']),
            'reviewer_verdict'  => fake()->randomElement(['correct', 'incorrect']),
            'disagreement_type' => 'no_disagreement',
            'reviewed_at'       => now(),
        ];
    }
}
