<?php

declare(strict_types=1);

namespace Tests\Feature\User;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Symfony\Component\HttpFoundation\Response;
use Tests\TestCase;

class UserAvatarTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        Storage::fake('avatars');
        config([
            'avatars.disk' => 'avatars',
            'avatars.cdn_url' => null,
        ]);
    }

    public function test_authenticated_user_can_upload_avatar(): void
    {
        if (! function_exists('imagewebp')) {
            $this->markTestSkipped('WebP encoding is not available in this PHP build.');
        }

        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $response = $this->post('/api/v1/users/avatar', [
            'avatar' => UploadedFile::fake()->image('avatar.jpg', 640, 480),
        ]);

        $response
            ->assertOk()
            ->assertJsonPath('data.id', $user->id)
            ->assertJsonStructure(['data' => ['avatar_url']]);

        $user->refresh();
        $this->assertNotNull($user->avatar_url);
        $this->assertStringContainsString('users/'.$user->id.'/avatar.webp', $user->avatar_url);

        Storage::disk('avatars')->assertExists("users/{$user->id}/avatar.webp");
        Storage::disk('avatars')->assertExists("users/{$user->id}/avatar_512.webp");
    }

    public function test_avatar_upload_replaces_previous_files(): void
    {
        if (! function_exists('imagewebp')) {
            $this->markTestSkipped('WebP encoding is not available in this PHP build.');
        }

        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->post('/api/v1/users/avatar', [
            'avatar' => UploadedFile::fake()->image('first.jpg', 500, 500),
        ])->assertOk();

        $this->post('/api/v1/users/avatar', [
            'avatar' => UploadedFile::fake()->image('second.jpg', 700, 500),
        ])
            ->assertOk()
            ->assertJsonPath('data.avatar_url', $user->fresh()->avatar_url);

        Storage::disk('avatars')->assertExists("users/{$user->id}/avatar.webp");
        Storage::disk('avatars')->assertExists("users/{$user->id}/avatar_512.webp");
    }

    public function test_authenticated_user_can_delete_avatar(): void
    {
        if (! function_exists('imagewebp')) {
            $this->markTestSkipped('WebP encoding is not available in this PHP build.');
        }

        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->post('/api/v1/users/avatar', [
            'avatar' => UploadedFile::fake()->image('avatar.jpg'),
        ])->assertOk();

        $this->deleteJson('/api/v1/users/avatar')
            ->assertOk()
            ->assertJsonPath('data.avatar_url', null);

        $this->assertNull($user->fresh()->avatar_url);
        Storage::disk('avatars')->assertMissing("users/{$user->id}/avatar.webp");
    }

    public function test_avatar_upload_requires_authentication(): void
    {
        $this->postJson('/api/v1/users/avatar', [
            'avatar' => UploadedFile::fake()->image('avatar.jpg'),
        ])->assertUnauthorized();
    }

    public function test_avatar_upload_validates_file_type_and_size(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->postJson('/api/v1/users/avatar', [
            'avatar' => UploadedFile::fake()->create('document.pdf', 100, 'application/pdf'),
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['avatar']);
    }
}
