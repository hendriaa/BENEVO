<?php

namespace Database\Seeders;

use App\Models\Campaign;
use App\Models\CampaignStatusLog;
use App\Models\Category;
use App\Models\CelenganTransaction;
use App\Models\CelenganWallet;
use App\Models\Donation;
use App\Models\Notification;
use App\Models\PaymentTransaction;
use App\Models\PayoutTransaction;
use App\Models\User;
use App\Services\NotificationService;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class NotificationSeeder extends Seeder
{
    public function run(): void
    {
        $notificationService = app(NotificationService::class);

        DB::transaction(function () use ($notificationService) {
            // 1. Users (tidak mengubah user_id 1 & 2 bawaan SQL import)
            $asya = User::firstOrCreate(
                ['email' => 'asya@benevo.test'],
                [
                    'name' => 'Asya Putri',
                    'phone' => '081234500001',
                    'password_hash' => Hash::make('Benevo123!'),
                    'role' => 'donatur',
                    'is_active' => true,
                ]
            );

            $otherDonor = User::firstOrCreate(
                ['email' => 'donor.lain@benevo.test'],
                [
                    'name' => 'Raka Pratama',
                    'phone' => '081234500002',
                    'password_hash' => Hash::make('Benevo123!'),
                    'role' => 'donatur',
                    'is_active' => true,
                ]
            );

            $operator = User::firstOrCreate(
                ['email' => 'operator.benevo@benevo.test'],
                [
                    'name' => 'Operator Benevo',
                    'phone' => '081234500003',
                    'password_hash' => Hash::make('Benevo123!'),
                    'role' => 'admin',
                    'is_active' => true,
                ]
            );

            // 2. Categories
            $categories = [
                'Bencana Alam' => Category::firstOrCreate(
                    ['category_name' => 'Bencana Alam'],
                    ['description' => 'Tanggap darurat dan pemulihan bencana alam', 'is_active' => true]
                ),
                'Medis & Kesehatan' => Category::firstOrCreate(
                    ['category_name' => 'Medis & Kesehatan'],
                    ['description' => 'Bantuan biaya pengobatan dan operasi medis', 'is_active' => true]
                ),
                'Lingkungan' => Category::firstOrCreate(
                    ['category_name' => 'Lingkungan'],
                    ['description' => 'Pelestarian alam, reboisasi, dan mitigasi karhutla', 'is_active' => true]
                ),
            ];

            // 3. Campaigns
            $campaigns = [
                'ntt' => Campaign::firstOrCreate(
                    ['slug' => 'bantuan-bencana-ntt-sandang-pangan-papan'],
                    [
                        'category_id' => $categories['Bencana Alam']->category_id,
                        'operator_id' => $operator->user_id,
                        'title' => 'Bantuan Bencana NTT : Sandang, Pangan, Papan',
                        'description' => 'Penyaluran kebutuhan pokok darurat untuk warga terdampak bencana di NTT.',
                        'target_amount' => 500000000,
                        'start_date' => '2026-09-01',
                        'end_date' => '2026-12-31',
                        'cover_image_url' => 'assets/images/campaigns/s2_ntt.png',
                        'status' => 'active',
                    ]
                ),
                'kanker' => Campaign::firstOrCreate(
                    ['slug' => 'genggaman-tangan-operasi-pejuang-kanker'],
                    [
                        'category_id' => $categories['Medis & Kesehatan']->category_id,
                        'operator_id' => $operator->user_id,
                        'title' => 'Genggaman Tangan, untuk Operasi Pejuang Kanker',
                        'description' => 'Bantuan biaya operasi dan perawatan kemoterapi pasien pejuang kanker.',
                        'target_amount' => 300000000,
                        'start_date' => '2026-09-05',
                        'end_date' => '2026-12-31',
                        'cover_image_url' => 'assets/images/campaigns/c1_kanker.png',
                        'status' => 'active',
                    ]
                ),
                'gempa_ntt' => Campaign::firstOrCreate(
                    ['slug' => 'bantuan-medis-korban-gempa-ntt'],
                    [
                        'category_id' => $categories['Medis & Kesehatan']->category_id,
                        'operator_id' => $operator->user_id,
                        'title' => 'Bantuan Medis Korban Gempa NTT',
                        'description' => 'Tim medis dan obat-obatan darurat untuk korban luka gempa NTT.',
                        'target_amount' => 250000000,
                        'start_date' => '2026-09-10',
                        'end_date' => '2026-12-31',
                        'cover_image_url' => 'assets/images/campaigns/s2_anak_ntt.png',
                        'status' => 'active',
                    ]
                ),
                'hutan' => Campaign::firstOrCreate(
                    ['slug' => 'patungan-untuk-hutan'],
                    [
                        'category_id' => $categories['Lingkungan']->category_id,
                        'operator_id' => $operator->user_id,
                        'title' => 'Patungan Untuk Hutan',
                        'description' => 'Penanaman bibit pohon endemik dan alat pemantau kebakaran hutan.',
                        'target_amount' => 200000000,
                        'start_date' => '2026-09-01',
                        'end_date' => '2026-12-31',
                        'cover_image_url' => 'assets/images/campaigns/s2_karhutla.png',
                        'status' => 'active',
                    ]
                ),
                'karhutla' => Campaign::firstOrCreate(
                    ['slug' => 'darurat-karhutla-kalimantan'],
                    [
                        'category_id' => $categories['Bencana Alam']->category_id,
                        'operator_id' => $operator->user_id,
                        'title' => 'Darurat Karhutla Kalimantan',
                        'description' => 'Kampanye tanggap darurat karhutla Kalimantan (dihentikan & dana dikembalikan).',
                        'target_amount' => 150000000,
                        'start_date' => '2026-09-01',
                        'end_date' => '2026-11-30',
                        'cover_image_url' => 'assets/images/campaigns/s2_karhutla.png',
                        'status' => 'cancelled',
                    ]
                ),
                'siaga' => Campaign::firstOrCreate(
                    ['slug' => 'celengan-siaga-bencana-indonesia'],
                    [
                        'category_id' => $categories['Bencana Alam']->category_id,
                        'operator_id' => $operator->user_id,
                        'title' => 'Celengan Siaga Bencana Indonesia',
                        'description' => 'Dana siap salur untuk respon cepat bencana di seluruh Indonesia.',
                        'target_amount' => 200000000,
                        'start_date' => '2026-09-01',
                        'end_date' => '2026-12-31',
                        'cover_image_url' => 'assets/images/campaigns/s2_banjir.png',
                        'status' => 'active',
                    ]
                ),
            ];

            if (Notification::forUser($asya->user_id)->exists()) {
                return;
            }

            // 4. Paid Donations & Payments for Asya
            $paidSpecs = [
                [
                    'campaign' => $campaigns['ntt'],
                    'amount' => 50000,
                    'method' => 'QRIS',
                    'provider' => 'Midtrans',
                    'tx_id' => '#BNV-20260927-334458',
                    'at' => '2026-09-27 14:32:00',
                    'read' => false,
                ],
                [
                    'campaign' => $campaigns['siaga'],
                    'amount' => 150000,
                    'method' => 'BCA Transfer',
                    'provider' => 'Midtrans',
                    'tx_id' => '#BNV-20260920-554433',
                    'at' => '2026-09-20 10:15:00',
                    'read' => true,
                ],
                [
                    'campaign' => $campaigns['gempa_ntt'],
                    'amount' => 500000,
                    'method' => 'BRI Virtual Account',
                    'provider' => 'Xendit',
                    'tx_id' => '#BNV-20260919-990011',
                    'at' => '2026-09-19 16:45:00',
                    'read' => true,
                ],
                [
                    'campaign' => $campaigns['kanker'],
                    'amount' => 170000,
                    'method' => 'BCA Virtual Account',
                    'provider' => 'Midtrans',
                    'tx_id' => '#BNV-20260915-776655',
                    'at' => '2026-09-15 09:20:00',
                    'read' => true,
                ],
                [
                    'campaign' => $campaigns['hutan'],
                    'amount' => 100000,
                    'method' => 'Mandiri Transfer',
                    'provider' => 'Midtrans',
                    'tx_id' => '#BNV-20260921-112233',
                    'at' => '2026-09-21 11:05:00',
                    'read' => false,
                ],
            ];

            foreach ($paidSpecs as $spec) {
                $donation = Donation::create([
                    'campaign_id' => $spec['campaign']->campaign_id,
                    'donor_id' => $asya->user_id,
                    'donor_name' => $asya->name,
                    'donor_email' => $asya->email,
                    'amount' => $spec['amount'],
                    'donor_message' => 'Semoga lekas pulih dan bermanfaat.',
                    'is_anonymous' => false,
                    'status' => Donation::STATUS_PAID,
                    'created_at' => $spec['at'],
                    'updated_at' => $spec['at'],
                ]);

                $payment = PaymentTransaction::create([
                    'donation_id' => $donation->donation_id,
                    'provider' => $spec['provider'],
                    'provider_transaction_id' => $spec['tx_id'],
                    'payment_method' => $spec['method'],
                    'amount' => $spec['amount'],
                    'status' => PaymentTransaction::STATUS_SUCCESS,
                    'paid_at' => $spec['at'],
                    'created_at' => $spec['at'],
                    'updated_at' => $spec['at'],
                ]);

                DB::table('financial_records')->insert([
                    'payment_id' => $payment->payment_id,
                    'payout_id' => null,
                    'transaction_type' => 'income',
                    'amount' => $spec['amount'],
                    'description' => "Donasi {$spec['tx_id']} untuk {$spec['campaign']->title}",
                    'transaction_date' => $spec['at'],
                    'created_at' => $spec['at'],
                ]);

                $createdNotifs = $notificationService->notifyPaymentStatusChanged($donation, $payment);
                foreach ($createdNotifs as $notif) {
                    $notif->created_at = $spec['at'];
                    if ($spec['read']) {
                        $notif->is_read = true;
                        $notif->read_at = $spec['at'];
                    }
                    $notif->save();
                }
            }

            // Pending donation for Asya
            $pendingDonation = Donation::create([
                'campaign_id' => $campaigns['hutan']->campaign_id,
                'donor_id' => $asya->user_id,
                'donor_name' => $asya->name,
                'donor_email' => $asya->email,
                'amount' => 100000,
                'is_anonymous' => false,
                'status' => Donation::STATUS_PENDING,
                'created_at' => '2026-10-25 13:10:00',
                'updated_at' => '2026-10-25 13:10:00',
            ]);

            $pendingPayment = PaymentTransaction::create([
                'donation_id' => $pendingDonation->donation_id,
                'provider' => 'Midtrans',
                'provider_transaction_id' => '#BNV-20261025-998877',
                'payment_method' => 'Mandiri Transfer',
                'amount' => 100000,
                'status' => PaymentTransaction::STATUS_PENDING,
                'payment_url' => url('/api/payments/BNV-20261025-998877'),
                'created_at' => '2026-10-25 13:10:00',
                'updated_at' => '2026-10-25 13:10:00',
            ]);

            $pendingNotif = $notificationService->notifyDonationPending($pendingDonation, $pendingPayment);
            if ($pendingNotif) {
                $pendingNotif->created_at = '2026-10-25 13:10:00';
                $pendingNotif->save();
            }

            // Failed / Expired donation for Asya
            $failedDonation = Donation::create([
                'campaign_id' => $campaigns['hutan']->campaign_id,
                'donor_id' => $asya->user_id,
                'donor_name' => $asya->name,
                'donor_email' => $asya->email,
                'amount' => 100000,
                'is_anonymous' => false,
                'status' => Donation::STATUS_FAILED,
                'created_at' => '2026-10-24 18:00:00',
                'updated_at' => '2026-10-24 18:00:00',
            ]);

            $failedPayment = PaymentTransaction::create([
                'donation_id' => $failedDonation->donation_id,
                'provider' => 'Midtrans',
                'provider_transaction_id' => '#BNV-20261024-334456-EXPIRED',
                'payment_method' => 'BCA Virtual Account',
                'amount' => 100000,
                'status' => PaymentTransaction::STATUS_EXPIRED,
                'created_at' => '2026-10-24 18:00:00',
                'updated_at' => '2026-10-24 18:00:00',
            ]);

            $failedNotifs = $notificationService->notifyPaymentStatusChanged(
                $failedDonation,
                $failedPayment,
                'Transaksi Dibatalkan Oleh Sistem Bank'
            );
            foreach ($failedNotifs as $notif) {
                $notif->created_at = '2026-10-24 18:00:00';
                $notif->save();
            }

            // Refunded donation for Asya (Darurat Karhutla Kalimantan -> Celengan Benevo)
            $refundDonation = Donation::create([
                'campaign_id' => $campaigns['karhutla']->campaign_id,
                'donor_id' => $asya->user_id,
                'donor_name' => $asya->name,
                'donor_email' => $asya->email,
                'amount' => 100000,
                'is_anonymous' => false,
                'status' => Donation::STATUS_REFUNDED,
                'created_at' => '2026-10-28 09:00:00',
                'updated_at' => '2026-10-28 09:00:00',
            ]);

            $refundPayment = PaymentTransaction::create([
                'donation_id' => $refundDonation->donation_id,
                'provider' => 'Celengan Benevo',
                'provider_transaction_id' => '#BNV-20261028-REFUND1',
                'payment_method' => 'Celengan Benevo',
                'amount' => 100000,
                'status' => PaymentTransaction::STATUS_REFUNDED,
                'paid_at' => '2026-10-28 09:00:00',
                'created_at' => '2026-10-28 09:00:00',
                'updated_at' => '2026-10-28 09:00:00',
            ]);

            $wallet = CelenganWallet::firstOrCreate(['user_id' => $asya->user_id], ['balance' => 0]);
            $wallet->increment('balance', 100000);
            CelenganTransaction::create([
                'wallet_id' => $wallet->id,
                'donation_id' => $refundDonation->donation_id,
                'type' => 'refund',
                'amount' => 100000,
                'description' => 'Refund 100% dari kampanye Darurat Karhutla Kalimantan',
                'created_at' => '2026-10-28 09:00:00',
            ]);

            $refundNotifs = $notificationService->notifyPaymentStatusChanged($refundDonation, $refundPayment);
            foreach ($refundNotifs as $notif) {
                $notif->created_at = '2026-10-28 09:00:00';
                $notif->save();
            }

            // 5. Payouts, Status Logs & Kabar Notifications (tanpa tabel baru)
            PayoutTransaction::firstOrCreate(
                ['provider' => 'Bank Mandiri', 'external_transaction_id' => 'PAYOUT-20260930-KANKER1'],
                [
                    'campaign_id' => $campaigns['kanker']->campaign_id,
                    'created_by' => $operator->user_id,
                    'recipient_name' => 'RS Kanker Rekanan Benevo',
                    'amount' => 143000000,
                    'description' => 'Pencairan dana operasi lanjutan pasien pejuang kanker stadium 3',
                    'status' => 'success',
                    'paid_at' => '2026-09-30 15:00:00',
                ]
            );

            $notificationService->notifyCampaignUpdate($campaigns['kanker'], [
                'update_type' => 'pencairan_dana',
                'title' => 'Genggaman Tangan, untuk Operasi Pejuang Kanker',
                'summary' => '30 September 2026 • Sebesar: Rp 143.000.000',
                'detail_story' => 'Dana sebesar Rp143.000.000 telah berhasil dicairkan ke rekening rumah sakit rekanan untuk membiayai operasi lanjutan pasien pejuang kanker stadium 3.',
                'published_at' => '2026-09-30 15:00:00',
            ]);

            $notificationService->notifyCampaignUpdate($campaigns['gempa_ntt'], [
                'update_type' => 'kabar_terbaru',
                'title' => 'Bantuan Medis Korban Gempa NTT',
                'summary' => '25 September 2026 • 68 Anak-Anak 70 Orang Dewasa Luka Luka',
                'detail_story' => 'Tim relawan medis telah tiba di posko bencana NTT untuk memberikan penanganan pertama pada 68 anak-anak dan 70 orang dewasa korban luka-luka.',
                'published_at' => '2026-09-25 11:30:00',
            ]);

            PayoutTransaction::firstOrCreate(
                ['provider' => 'Bank BCA', 'external_transaction_id' => 'PAYOUT-20260918-HUTAN2'],
                [
                    'campaign_id' => $campaigns['hutan']->campaign_id,
                    'created_by' => $operator->user_id,
                    'recipient_name' => 'Komunitas Konservasi Hutan',
                    'amount' => 13500000,
                    'description' => 'Pembelian 250 bibit pohon endemik dan alat pemantau kebakaran hutan',
                    'status' => 'success',
                    'paid_at' => '2026-09-18 14:00:00',
                ]
            );

            $notificationService->notifyCampaignUpdate($campaigns['hutan'], [
                'update_type' => 'pencairan_dana',
                'title' => 'Patungan Untuk Hutan',
                'summary' => '18 September 2026 • Sebesar: Rp 13.500.000',
                'detail_story' => 'Sebesar Rp13.500.000 dana tahap 2 telah disalurkan untuk pembelian 250 bibit pohon endemik dan alat pemantau kebakaran hutan.',
                'published_at' => '2026-09-18 14:00:00',
            ]);

            CampaignStatusLog::create([
                'campaign_id' => $campaigns['karhutla']->campaign_id,
                'changed_by' => $operator->user_id,
                'old_status' => 'active',
                'new_status' => 'cancelled',
                'reason' => 'Kampanye dihentikan dan seluruh dana dikembalikan 100% ke Celengan Benevo.',
                'changed_at' => '2026-10-28 08:45:00',
            ]);

            $notificationService->notifyCampaignUpdate($campaigns['karhutla'], [
                'update_type' => 'kampanye_dihentikan',
                'title' => 'Darurat Karhutla Kalimantan',
                'summary' => '28 Oktober 2026 • Refund 100% dari kampanye',
                'detail_story' => 'Kampanye Darurat Karhutla Kalimantan telah dihentikan. Seluruh donasi sebesar Rp 100.000 telah dikembalikan 100% ke saldo Celengan Benevo Anda.',
                'published_at' => '2026-10-28 08:50:00',
            ]);

            // 6. Seed 1 donation & notification for secondary donor
            $otherDonation = Donation::create([
                'campaign_id' => $campaigns['ntt']->campaign_id,
                'donor_id' => $otherDonor->user_id,
                'donor_name' => $otherDonor->name,
                'donor_email' => $otherDonor->email,
                'amount' => 75000,
                'is_anonymous' => false,
                'status' => Donation::STATUS_PAID,
                'created_at' => '2026-10-29 10:00:00',
                'updated_at' => '2026-10-29 10:00:00',
            ]);

            $otherPayment = PaymentTransaction::create([
                'donation_id' => $otherDonation->donation_id,
                'provider' => 'Midtrans',
                'provider_transaction_id' => '#BNV-20261029-OTHER1',
                'payment_method' => 'GoPay',
                'amount' => 75000,
                'status' => PaymentTransaction::STATUS_SUCCESS,
                'paid_at' => '2026-10-29 10:00:00',
                'created_at' => '2026-10-29 10:00:00',
                'updated_at' => '2026-10-29 10:00:00',
            ]);

            $notificationService->notifyPaymentStatusChanged($otherDonation, $otherPayment);
        });
    }
}
