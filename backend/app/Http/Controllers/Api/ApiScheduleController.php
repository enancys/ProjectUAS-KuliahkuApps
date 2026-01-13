<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Schedule;
use App\Models\Course;
use Illuminate\Http\Request;
use Carbon\Carbon;

class ApiScheduleController extends Controller
{
    /**
     * Display a listing of the schedules.
     */
    public function index(Request $request)
    {
        $schedules = Schedule::with('course')->where('user_id', $request->user()->id)->get();

        return response()->json([
            'success' => true,
            'data' => $schedules
        ]);
    }

    /**
     * Store a newly created schedule.
     */
    public function store(Request $request)
    {
        $request->validate([
            'course_id' => 'required|exists:courses,id',
            'hari' => 'required|string|max:20',
            'jam_mulai' => 'required|date_format:H:i',
            'jam_selesai' => 'required|date_format:H:i|after:jam_mulai',
            'ruangan' => 'required|string|max:50',
        ]);

        $schedule = Schedule::create([
            'user_id' => $request->user()->id,
            'course_id' => $request->course_id,
            'hari' => $request->hari,
            'jam_mulai' => $request->jam_mulai,
            'jam_selesai' => $request->jam_selesai,
            'ruangan' => $request->ruangan,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Jadwal kuliah berhasil ditambahkan',
            'data' => $schedule
        ], 201);
    }

    /**
     * Display the specified schedule.
     */
    public function show(string $id, Request $request)
    {
        $schedule = Schedule::with('course')->where('id', $id)->where('user_id', $request->user()->id)->first();

        if (!$schedule) {
            return response()->json([
                'success' => false,
                'message' => 'Jadwal tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $schedule
        ]);
    }

    /**
     * Update the specified schedule.
     */
    public function update(Request $request, string $id)
    {
        $schedule = Schedule::where('id', $id)->where('user_id', $request->user()->id)->first();

        if (!$schedule) {
            return response()->json([
                'success' => false,
                'message' => 'Jadwal tidak ditemukan'
            ], 404);
        }

        $request->validate([
            'course_id' => 'required|exists:courses,id',
            'hari' => 'required|string|max:20',
            'jam_mulai' => 'required|date_format:H:i',
            'jam_selesai' => 'required|date_format:H:i|after:jam_mulai',
            'ruangan' => 'required|string|max:50',
        ]);

        $schedule->update([
            'course_id' => $request->course_id,
            'hari' => $request->hari,
            'jam_mulai' => $request->jam_mulai,
            'jam_selesai' => $request->jam_selesai,
            'ruangan' => $request->ruangan,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Jadwal kuliah berhasil diperbarui',
            'data' => $schedule
        ]);
    }

    /**
     * Remove the specified schedule.
     */
    public function destroy(string $id, Request $request)
    {
        $schedule = Schedule::where('id', $id)->where('user_id', $request->user()->id)->first();

        if (!$schedule) {
            return response()->json([
                'success' => false,
                'message' => 'Jadwal tidak ditemukan'
            ], 404);
        }

        $schedule->delete();

        return response()->json([
            'success' => true,
            'message' => 'Jadwal kuliah berhasil dihapus'
        ]);
    }
    public function near(Request $request)
    {
        $hariIndo = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];

        $todayIndex = Carbon::today()->dayOfWeek;
        $nextDaysIndex = [];

        for ($i = 0; $i <= 3; $i++) {
            $nextDaysIndex[] = ($todayIndex + $i) % 7;
        }

        $nextDaysNames = array_map(fn($i) => $hariIndo[$i], $nextDaysIndex);

        $schedules = Schedule::with('course') // 🔥 INI KUNCINYA
            ->where('user_id', $request->user()->id) // ⚠️ JANGAN LUPA USER
            ->whereIn('hari', $nextDaysNames)
            ->orderByRaw("FIELD(hari, '" . implode("','", $nextDaysNames) . "')")
            ->orderBy('jam_mulai')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $schedules
        ]);
    }


}
