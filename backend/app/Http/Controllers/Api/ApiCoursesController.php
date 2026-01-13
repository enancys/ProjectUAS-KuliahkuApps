<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Course;
use Illuminate\Http\Request;

class ApiCoursesController extends Controller
{
    /**
     * ----------------------------------------------------
     * COURSE API
     * Semua data hanya milik USER yang sedang login
     * ----------------------------------------------------
     */

    /**
     * Display a listing of the courses (BY USER LOGIN)
     */
    public function index(Request $request)
    {
        $courses = Course::where('user_id', $request->user()->id)->get();

        return response()->json([
            'success' => true,
            'data' => $courses
        ]);
    }

    /**
     * Store a newly created course
     */
    public function store(Request $request)
    {
        $request->validate([
            'kode_mk' => 'required|string|max:20|unique:courses,kode_mk',
            'nama_mk' => 'required|string|max:150',
            'sks' => 'required|integer|min:1|max:6'
        ]);

        $course = Course::create([
            'user_id' => $request->user()->id, // 🔐 IKAT KE USER LOGIN
            'kode_mk' => $request->kode_mk,
            'nama_mk' => $request->nama_mk,
            'sks' => $request->sks
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Mata kuliah berhasil ditambahkan',
            'data' => $course
        ], 201);
    }

    /**
     * Display the specified course (ONLY OWNER)
     */
    public function show(Request $request, string $id)
    {
        $course = Course::where('id', $id)
            ->where('user_id', $request->user()->id)
            ->first();

        if (!$course) {
            return response()->json([
                'success' => false,
                'message' => 'Mata kuliah tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $course
        ]);
    }

    /**
     * Update the specified course (ONLY OWNER)
     */
    public function update(Request $request, string $id)
    {
        $course = Course::where('id', $id)
            ->where('user_id', $request->user()->id)
            ->first();

        if (!$course) {
            return response()->json([
                'success' => false,
                'message' => 'Mata kuliah tidak ditemukan'
            ], 404);
        }

        $request->validate([
            'kode_mk' => 'required|string|max:20|unique:courses,kode_mk,' . $id,
            'nama_mk' => 'required|string|max:150',
            'sks' => 'required|integer|min:1|max:6'
        ]);

        $course->update([
            'kode_mk' => $request->kode_mk,
            'nama_mk' => $request->nama_mk,
            'sks' => $request->sks
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Mata kuliah berhasil diperbarui',
            'data' => $course
        ]);
    }

    /**
     * Remove the specified course (ONLY OWNER)
     */
    public function destroy(Request $request, string $id)
    {
        $course = Course::where('id', $id)
            ->where('user_id', $request->user()->id)
            ->first();

        if (!$course) {
            return response()->json([
                'success' => false,
                'message' => 'Mata kuliah tidak ditemukan'
            ], 404);
        }

        $course->delete();

        return response()->json([
            'success' => true,
            'message' => 'Mata kuliah berhasil dihapus'
        ]);
    }
}
