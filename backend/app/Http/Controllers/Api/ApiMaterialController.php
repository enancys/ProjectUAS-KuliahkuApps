<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Material;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class ApiMaterialController extends Controller
{
    /**
     * ==========================================================
     * BANK MATERI (GLOBAL)
     * ==========================================================
     */

    /**
     * GET /materials
     */
    public function index()
    {
        $materials = Material::with('uploader')
            ->latest()
            ->get();

        return response()->json([
            'success' => true,
            'data' => $materials
        ]);
    }

    /**
     * POST /materials
     * Upload materi + thumbnail
     */
    public function store(Request $request)
    {
        $request->validate([
            'judul' => 'required|string|max:150',
            'deskripsi' => 'nullable|string',
            'file' => 'required|file|mimes:pdf,doc,docx,ppt,pptx',
            'thumbnail' => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
        ]);

        // Upload file materi
        $filePath = $request->file('file')->store('materials', 'public');

        // Upload thumbnail (jika ada)
        $thumbnailPath = null;
        if ($request->hasFile('thumbnail')) {
            $thumbnailPath = $request->file('thumbnail')
                ->store('materials/thumbnails', 'public');
        }

        $material = Material::create([
            'judul' => $request->judul,
            'deskripsi' => $request->deskripsi,
            'file' => $filePath,
            'thumbnail' => $thumbnailPath,
            'tipe' => $request->file('file')->extension(),
            'uploaded_by' => $request->user()->id,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Materi berhasil diupload',
            'data' => $material
        ], 201);
    }

    /**
     * GET /materials/{id}
     */
    public function show(string $id)
    {
        $material = Material::with('uploader')->find($id);

        if (!$material) {
            return response()->json([
                'success' => false,
                'message' => 'Materi tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $material
        ]);
    }

    /**
     * PUT /materials/{id}
     */
    public function update(Request $request, string $id)
    {
        $material = Material::find($id);

        if (!$material) {
            return response()->json([
                'success' => false,
                'message' => 'Materi tidak ditemukan'
            ], 404);
        }

        $request->validate([
            'judul' => 'required|string|max:150',
            'deskripsi' => 'nullable|string',
            'file' => 'nullable|file|mimes:pdf,doc,docx,ppt,pptx',
            'thumbnail' => 'nullable|image|mimes:jpg,jpeg,png|max:2048',
        ]);

        // Ganti file materi
        if ($request->hasFile('file')) {
            Storage::disk('public')->delete($material->file);

            $material->file = $request->file('file')
                ->store('materials', 'public');
            $material->tipe = $request->file('file')->extension();
        }

        // Ganti thumbnail
        if ($request->hasFile('thumbnail')) {
            if ($material->thumbnail) {
                Storage::disk('public')->delete($material->thumbnail);
            }

            $material->thumbnail = $request->file('thumbnail')
                ->store('materials/thumbnails', 'public');
        }

        $material->update([
            'judul' => $request->judul,
            'deskripsi' => $request->deskripsi,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Materi berhasil diperbarui',
            'data' => $material
        ]);
    }

    /**
     * DELETE /materials/{id}
     */
    public function destroy(string $id)
    {
        $material = Material::find($id);

        if (!$material) {
            return response()->json([
                'success' => false,
                'message' => 'Materi tidak ditemukan'
            ], 404);
        }

        Storage::disk('public')->delete($material->file);

        if ($material->thumbnail) {
            Storage::disk('public')->delete($material->thumbnail);
        }

        $material->delete();

        return response()->json([
            'success' => true,
            'message' => 'Materi berhasil dihapus'
        ]);
    }

    /**
     * ==========================================================
     * USER – MATERI SAYA
     * ==========================================================
     */

    /**
     * GET /materials/my-materials
     */
    public function myMaterials(Request $request)
    {
        return response()->json([
            'success' => true,
            'data' => $request->user()
                ->materials()
                ->with('uploader')
                ->get()
        ]);
    }

    /**
     * POST /materials/{id}/enroll
     */
    public function enroll($id, Request $request)
    {
        Material::findOrFail($id);

        $request->user()
            ->materials()
            ->syncWithoutDetaching([$id]);

        return response()->json([
            'success' => true,
            'message' => 'Materi berhasil ditambahkan'
        ]);
    }

    /**
     * DELETE /materials/{id}/unenroll
     */
    public function unenroll($id, Request $request)
    {
        $request->user()->materials()->detach($id);

        return response()->json([
            'success' => true,
            'message' => 'Materi berhasil dikeluarkan'
        ]);
    }

    /**
     * ==========================================================
     * DOWNLOAD (ONLY ENROLLED USER)
     * ==========================================================
     */

    /**
     * GET /materials/{id}/download
     */
    public function download(string $id, Request $request)
    {
        $material = Material::findOrFail($id);

        $isEnrolled = $request->user()
            ->materials()
            ->where('material_id', $id)
            ->exists();

        if (!$isEnrolled) {
            return response()->json([
                'success' => false,
                'message' => 'Anda belum terdaftar pada materi ini'
            ], 403);
        }

        return response()->download(
            storage_path('app/public/' . $material->file)
        );
    }
}
