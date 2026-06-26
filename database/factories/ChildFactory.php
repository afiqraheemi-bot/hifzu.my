<?php

namespace Database\Factories;

use App\Modules\Child\Infrastructure\Models\Child;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Child>
 */
class ChildFactory extends Factory
{
    protected $model = Child::class;

    public function definition(): array
    {
        return [
            'name'          => fake()->firstName(),
            'date_of_birth' => fake()->dateTimeBetween('-15 years', '-3 years')->format('Y-m-d'),
            'gender'        => fake()->randomElement(['male', 'female']),
        ];
    }
}
