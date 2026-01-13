<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;

class ApiUserController extends Controller
{
    public function index()
    {
        return response()->json([
            'success' => true,
            'data' => User::select(
                'id',
                'name',
                'email',
                'picture',
                'role',
                'created_at'
            )->get()->map(function ($user) {
                $user->picture = $user->picture
                    ? asset('storage/' . $user->picture)
                    : null;
                return $user;
            })
        ]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:100',
            'email' => 'required|email|unique:users,email',
            'picture' => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
            'password' => 'required|min:6',
            'role' => 'required|in:mahasiswa,dosen,admin'
        ]);

        $picturePath = null;

        if ($request->hasFile('picture')) {
            $picturePath = $request->file('picture')
                ->store('users', 'public');
        }

        $user = User::create([
            'name' => $request->name,
            'email' => $request->email,
            'picture' => $picturePath,
            'password' => Hash::make($request->password),
            'role' => $request->role
        ]);

        $user->picture = $picturePath
            ? asset('storage/' . $picturePath)
            : null;

        return response()->json([
            'success' => true,
            'message' => 'User berhasil ditambahkan',
            'data' => $user
        ], 201);
    }

    public function show(string $id)
    {
        $user = User::find($id);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'User tidak ditemukan'
            ], 404);
        }

        $user->picture = $user->picture
            ? asset('storage/' . $user->picture)
            : null;

        return response()->json([
            'success' => true,
            'data' => $user
        ]);
    }

    public function update(Request $request, string $id)
    {
        $user = User::find($id);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'User tidak ditemukan'
            ], 404);
        }

        $request->validate([
            'name' => 'required|string|max:100',
            'email' => 'required|email|unique:users,email,' . $id,
            'picture' => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
            'password' => 'nullable|min:6',
            'role' => 'required|in:mahasiswa,dosen,admin'
        ]);

        // Upload foto baru
        if ($request->hasFile('picture')) {

            // Hapus foto lama
            if ($user->picture && Storage::disk('public')->exists($user->picture)) {
                Storage::disk('public')->delete($user->picture);
            }

            $user->picture = $request->file('picture')
                ->store('users', 'public');
        }

        $user->name = $request->name;
        $user->email = $request->email;
        $user->role = $request->role;

        if ($request->filled('password')) {
            $user->password = Hash::make($request->password);
        }

        $user->save();

        $user->picture = $user->picture
            ? asset('storage/' . $user->picture)
            : null;

        return response()->json([
            'success' => true,
            'message' => 'User berhasil diperbarui',
            'data' => $user
        ]);
    }

    public function destroy(string $id)
    {
        $user = User::find($id);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'User tidak ditemukan'
            ], 404);
        }

        if ($user->picture && Storage::disk('public')->exists($user->picture)) {
            Storage::disk('public')->delete($user->picture);
        }

        $user->delete();

        return response()->json([
            'success' => true,
            'message' => 'User berhasil dihapus'
        ]);
    }

    public function profile(Request $request)
    {
        $user = $request->user();

        $user->picture = $user->picture
            ? asset('storage/' . $user->picture)
            : null;

        return response()->json([
            'success' => true,
            'data' => $user
        ]);
    }
}
