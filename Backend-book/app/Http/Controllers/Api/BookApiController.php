<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Book;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Storage as FacadesStorage;

class BookApiController extends Controller
{
    /**
     * Display a paginated listing of all books.
     */
    public function index()
    {
        $books = Book::latest()->paginate(20);
        return response()->json($books, 200);
    }

    /**
     * Store a newly created book.
     */
    public function store(Request $request)
    {
        $data = $request->validate([
            'title' => 'required|max:255',
            'author' => 'required|max:255',
            'category' => 'required|max:255',
            'published_year' => 'required|integer|min:1000',
            'pages' => 'required|integer|min:1',
            'language' => 'required|max:50',
            'description' => 'required',
            'stock' => 'required|integer|min:0',
            'price' => 'required|numeric|min:0',
            'image' => 'nullable|image|mimes:jpg,jpeg,png|max:10240',
        ]);

        if ($request->hasFile('image')) {
            $data['image'] = $request->file('image')->store('books', 'public');
        } else {
            $data['image'] = 'default.jpg';
        }

        $book = Book::create($data);
        $book->image_url = $book->image 
        ? url(FacadesStorage::url($book->image)) 
        : asset('storage/default.jpg');
        return response()->json($book, 201);
    }

    /**
     * Display the specified book.
     */
    public function show(string $id)
    {
        $book = Book::findOrFail($id);
        return response()->json($book);
    }

    /**
     * Update the specified book.
     */
    public function update(Request $request, string $id)
    {
        $book = Book::findOrFail($id);

        $data = $request->validate([
            'title' => 'required|max:255',
            'author' => 'required|max:255',
            'category' => 'required|max:255',
            'published_year' => 'required|integer|min:1000',
            'pages' => 'required|integer|min:1',
            'language' => 'required|max:50',
            'description' => 'required',
            'stock' => 'required|integer|min:0',
            'price' => 'required|numeric|min:0',
            'image' => 'nullable|image|mimes:jpg,jpeg,png|max:10240',
        ]);

        if ($request->hasFile('image')) {
            if ($book->image && $book->image !== 'default.jpg' && Storage::disk('public')->exists($book->image)) {
                Storage::disk('public')->delete($book->image);
            }
            $data['image'] = $request->file('image')->store('books', 'public');
        }

        $book->update($data);
        $book->image_url = $book->image 
        ? url(FacadesStorage::url($book->image)) 
        : asset('storage/default.jpg');
        return response()->json($book, 200);
    }

    /**
     * Remove the specified book from storage.
     */
    public function destroy(string $id)
    {
        $book = Book::findOrFail($id);

        if ($book->image && $book->image !== 'default.jpg' && Storage::disk('public')->exists($book->image)) {
            Storage::disk('public')->delete($book->image);
        }

        $book->delete();
        return response()->json(['message' => 'Book deleted'], 200);
    }
}
