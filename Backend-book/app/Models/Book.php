<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Storage;

class Book extends Model
{
    use HasFactory;

    protected $fillable = [
        'title',
        'author',
        'category',
        'published_year',
        'pages',
        'language',
        'image',
        'description',
        'stock',
        'price',
    ];

    // Append the computed attribute to the JSON response
    protected $appends = ['image_url'];

    // Accessor for full image URL
    public function getImageUrlAttribute()
    {
        if ($this->image && Storage::disk('public')->exists($this->image)) {
            return url(Storage::url($this->image)); 
        }

        // Fallback to default image
        return asset('storage/default.jpg');
    }
}
