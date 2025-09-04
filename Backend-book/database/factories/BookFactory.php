<?php

namespace Database\Factories;

use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends \Illuminate\Database\Eloquent\Factories\Factory<\App\Models\Book>
 */
class BookFactory extends Factory
{
    public function definition(): array
    {
        return [
            'title' => $this->faker->sentence(3), // random book title
            'author' => $this->faker->name(),
            'category' => $this->faker->randomElement(['Fiction', 'Science', 'History', 'Technology', 'Biography']),
            'published_year' => $this->faker->year(),
            'pages' => $this->faker->numberBetween(100, 1000),
            'language' => $this->faker->randomElement(['English', 'French', 'Spanish', 'Khmer']),
            'image' => 'default.jpg', // placeholder, replace later with upload
            'description' => $this->faker->paragraph(3), 
            'stock' => $this->faker->numberBetween(0, 50),
            'price' => $this->faker->randomFloat(2, 5, 100),
        ];
    }
}
