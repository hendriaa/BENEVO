<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreCampaignStep2Request;
use App\Http\Requests\StoreCampaignStep3Request;
use Illuminate\Http\Request;

class OperatorCampaignWizardController extends Controller
{
    public function step2(Request $request)
    {
        if ($request->filled('kategori')) {
            session(['campaign_draft.kategori' => $request->query('kategori')]);
        }
        $draft = session('campaign_draft', []);
        $kategori = $draft['kategori'] ?? 'Bantuan Medis';

        return view('kampanye.create-step2', compact('draft', 'kategori'));
    }

    public function storeStep2(StoreCampaignStep2Request $request)
    {
        $draft = session('campaign_draft', []);
        $draft = array_merge($draft, $request->validated());
        session(['campaign_draft' => $draft]);

        return redirect()->route('operator.kampanye.create.step3');
    }

    public function step3()
    {
        $draft = session('campaign_draft', []);
        return view('kampanye.create-step3', compact('draft'));
    }

    public function storeStep3(StoreCampaignStep3Request $request)
    {
        $uploaded = session('campaign_draft.legalitas', []);
        foreach (['surat_diagnosis', 'estimasi_biaya', 'ktp_kk', 'dokumen_tambahan'] as $field) {
            if ($request->hasFile($field)) {
                foreach ($request->file($field) as $file) {
                    $path = $file->store('private/kampanye_legalitas');
                    $uploaded[$field][] = [
                        'name' => $file->getClientOriginalName(),
                        'path' => $path,
                    ];
                }
            }
        }
        session(['campaign_draft.legalitas' => $uploaded]);

        return redirect()->route('operator.manajemen-kampanye')
            ->with('success', 'Draft kampanye dan dokumen legalitas berhasil disimpan.');
    }
}
