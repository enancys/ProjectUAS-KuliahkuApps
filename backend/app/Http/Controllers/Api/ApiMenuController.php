<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Menu;
use Illuminate\Http\Request;

class ApiMenuController extends Controller
{
    /**
     * Display a listing of menus
     * GET /api/menus
     */
    public function index()
    {
        $menus = Menu::where('is_active', true)
            ->orderBy('order')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $menus
        ]);
    }

    /**
     * Store a newly created menu
     * POST /api/menus
     */
    public function store(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:100',
            'icon' => 'required|string|max:50',
            'route' => 'required|string|max:100',
            'order' => 'nullable|integer',
            'is_active' => 'nullable|boolean',
        ]);

        $menu = Menu::create([
            'title' => $request->title,
            'icon' => $request->icon,
            'route' => $request->route,
            'order' => $request->order ?? 0,
            'is_active' => $request->is_active ?? true,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Menu berhasil ditambahkan',
            'data' => $menu
        ], 201);
    }

    /**
     * Display the specified menu
     * GET /api/menus/{id}
     */
    public function show(string $id)
    {
        $menu = Menu::find($id);

        if (!$menu) {
            return response()->json([
                'success' => false,
                'message' => 'Menu tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $menu
        ]);
    }

    /**
     * Update the specified menu
     * PUT /api/menus/{id}
     */
    public function update(Request $request, string $id)
    {
        $menu = Menu::find($id);

        if (!$menu) {
            return response()->json([
                'success' => false,
                'message' => 'Menu tidak ditemukan'
            ], 404);
        }

        $request->validate([
            'title' => 'required|string|max:100',
            'icon' => 'required|string|max:50',
            'route' => 'required|string|max:100',
            'order' => 'nullable|integer',
            'is_active' => 'nullable|boolean',
        ]);

        $menu->update([
            'title' => $request->title,
            'icon' => $request->icon,
            'route' => $request->route,
            'order' => $request->order ?? $menu->order,
            'is_active' => $request->is_active ?? $menu->is_active,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Menu berhasil diperbarui',
            'data' => $menu
        ]);
    }

    /**
     * Remove the specified menu
     * DELETE /api/menus/{id}
     */
    public function destroy(string $id)
    {
        $menu = Menu::find($id);

        if (!$menu) {
            return response()->json([
                'success' => false,
                'message' => 'Menu tidak ditemukan'
            ], 404);
        }

        $menu->delete();

        return response()->json([
            'success' => true,
            'message' => 'Menu berhasil dihapus'
        ]);
    }
}
