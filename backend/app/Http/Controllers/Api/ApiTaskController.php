<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Task;
use Illuminate\Http\Request;
use Carbon\Carbon;

class ApiTaskController extends Controller
{
    /**
     * Display a listing of the tasks.
     */
    public function index(Request $request)
    {
        $tasks = Task::with('course')
            ->where('user_id', $request->user()->id)
            ->get();

        return response()->json([
            'success' => true,
            'data' => $tasks
        ]);
    }

    /**
     * Store a newly created task.
     */
    public function store(Request $request)
    {
        $request->validate([
            'course_id' => 'required|exists:courses,id',
            'judul' => 'required|string|max:150',
            'deskripsi' => 'required|string',
            'deadline' => 'required|date'
        ]);

        $task = Task::create([
            'user_id' => $request->user()->id, // 🔥 FIX UTAMA
            'course_id' => $request->course_id,
            'judul' => $request->judul,
            'deskripsi' => $request->deskripsi,
            'deadline' => $request->deadline
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Tugas berhasil ditambahkan',
            'data' => $task
        ], 201);
    }

    /**
     * Display the specified task.
     */
    public function show(string $id, Request $request)
    {
        $task = Task::with('course')
            ->where('id', $id)
            ->where('user_id', $request->user()->id)
            ->first();

        if (!$task) {
            return response()->json([
                'success' => false,
                'message' => 'Tugas tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $task
        ]);
    }

    /**
     * Update the specified task.
     */
    public function update(Request $request, string $id)
    {
        $task = Task::where('id', $id)
            ->where('user_id', $request->user()->id)
            ->first();

        if (!$task) {
            return response()->json([
                'success' => false,
                'message' => 'Tugas tidak ditemukan'
            ], 404);
        }

        $request->validate([
            'course_id' => 'required|exists:courses,id',
            'judul' => 'required|string|max:150',
            'deskripsi' => 'required|string',
            'deadline' => 'required|date'
        ]);

        $task->update([
            'course_id' => $request->course_id,
            'judul' => $request->judul,
            'deskripsi' => $request->deskripsi,
            'deadline' => $request->deadline
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Tugas berhasil diperbarui',
            'data' => $task
        ]);
    }

    /**
     * Remove the specified task.
     */
    public function destroy(string $id, Request $request)
    {
        $task = Task::where('id', $id)
            ->where('user_id', $request->user()->id)
            ->first();

        if (!$task) {
            return response()->json([
                'success' => false,
                'message' => 'Tugas tidak ditemukan'
            ], 404);
        }

        $task->delete();

        return response()->json([
            'success' => true,
            'message' => 'Tugas berhasil dihapus'
        ]);
    }


    // Deadline controller

    public function nearDeadline(Request $request)
    {
        $today = Carbon::today();
        $limit = Carbon::today()->addDays(3);

        $tasks = Task::with('course')
            ->where('user_id', $request->user()->id)
            ->whereDate('deadline', '>=', $today)
            ->whereDate('deadline', '<=', $limit)
            ->orderBy('deadline', 'asc')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $tasks
        ]);
    }



}
