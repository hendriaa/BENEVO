<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class EditProfileApiTest extends TestCase
{
    use DatabaseTransactions;

    public function test_donor_can_update_profile_fields_and_avatar(): void
    {
        Storage::fake('public');

        $user = User::create([
            'name'          => 'Donatur Test',
            'email'         => 'donatur_edit_' . uniqid() . '@benevo.org',
            'phone'         => '081200001111',
            'password_hash' => Hash::make('password123'),
            'role'          => 'donatur',
            'is_active'     => true,
        ]);

        Sanctum::actingAs($user);

        $newEmail = 'updated_' . uniqid() . '@benevo.org';

        $response = $this->putJson('/api/profile', [
            'name'        => 'Donatur Updated',
            'email'       => $newEmail,
            'phone'       => '081299998888',
            'nik'         => '2171012345678901',
            'gender'      => 'Perempuan',
            'birth_place' => 'Kota Batam',
            'birth_date'  => '15 July 2002',
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('message', 'Profil berhasil diperbarui.')
            ->assertJsonPath('data.name', 'Donatur Updated')
            ->assertJsonPath('data.email', $newEmail)
            ->assertJsonPath('data.phone', '081299998888')
            ->assertJsonPath('data.nik', '2171012345678901')
            ->assertJsonPath('data.gender', 'Perempuan')
            ->assertJsonPath('data.birth_place', 'Kota Batam')
            ->assertJsonPath('data.birth_date', '15 July 2002');

        $this->assertDatabaseHas('users', [
            'user_id'     => $user->user_id,
            'name'        => 'Donatur Updated',
            'email'       => $newEmail,
            'phone'       => '081299998888',
            'nik'         => '2171012345678901',
            'gender'      => 'Perempuan',
            'birth_place' => 'Kota Batam',
            'birth_date'  => '15 July 2002',
        ]);

        $avatarFile = UploadedFile::fake()->create('avatar.jpg', 100, 'image/jpeg');

        $uploadResponse = $this->post('/api/profile', [
            'name'   => 'Donatur Avatar',
            'email'  => $newEmail,
            'avatar' => $avatarFile,
        ], ['Accept' => 'application/json']);

        $uploadResponse->assertStatus(200)
            ->assertJsonPath('data.name', 'Donatur Avatar');

        $freshUser = $user->fresh();
        $this->assertNotNull($freshUser->avatar);
        Storage::disk('public')->assertExists($freshUser->avatar);
    }
}
