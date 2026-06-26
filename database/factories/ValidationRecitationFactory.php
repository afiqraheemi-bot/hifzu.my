<?php

namespace Database\Factories;

use App\Modules\AI\Infrastructure\Models\ValidationRecitation;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<ValidationRecitation>
 */
class ValidationRecitationFactory extends Factory
{
    protected $model = ValidationRecitation::class;

    public function definition(): array
    {
        $score = fake()->randomFloat(2, 60, 100);

        return [
            'target_text'          => 'قُلْ هُوَ اللَّهُ أَحَدٌ',
            'transcript'           => 'قل هو الله احد',
            'accuracy_score'       => $score,
            'critical_error_count' => $score < 80 ? fake()->numberBetween(1, 3) : 0,
            'warning_count'        => fake()->numberBetween(0, 2),
            'tajwid_note_count'    => fake()->numberBetween(0, 2),
            'errors_json'          => [],
            'words_json'           => [],
            'review_status'        => 'not_reviewed',
            'review_count'         => 0,
            'source'               => fake()->randomElement(['transcript', 'audio']),
        ];
    }
}
