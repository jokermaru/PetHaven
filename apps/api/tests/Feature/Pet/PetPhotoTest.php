<?php

declare(strict_types=1);

namespace Tests\Feature\Pet;

use App\Models\Organization;
use App\Models\Pet;
use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class PetPhotoTest extends TestCase
{
    use RefreshDatabase;

    private Organization $org;

    private User $owner;

    private string $token;

    protected function setUp(): void
    {
        parent::setUp();

        Storage::fake('avatars');
        config([
            'avatars.disk' => 'avatars',
            'avatars.cdn_url' => null,
        ]);

        $this->org = Organization::factory()->create();
        $this->owner = $this->memberWithRole('owner');
        $this->token = $this->owner->createToken('pet-photo-test')->plainTextToken;
    }

    public function test_owner_can_upload_pet_photo(): void
    {
        $pet = Pet::factory()->for($this->org)->create([
            'owner_user_id' => $this->owner->id,
        ]);

        $response = $this->post(
            "/api/v1/pets/{$pet->id}/photo",
            ['photo' => UploadedFile::fake()->image('pet.jpg', 640, 480)],
            $this->headers(),
        );

        $response
            ->assertOk()
            ->assertJsonStructure(['data' => ['photo_url']]);

        $pet->refresh();
        $this->assertNotNull($pet->photo_url);
        $this->assertStringContainsString("pets/{$pet->id}/photo.webp", $pet->photo_url);
        Storage::disk('avatars')->assertExists("pets/{$pet->id}/photo.webp");
    }

    public function test_owner_can_delete_pet_photo(): void
    {
        $pet = Pet::factory()->for($this->org)->create([
            'owner_user_id' => $this->owner->id,
        ]);

        $this->post(
            "/api/v1/pets/{$pet->id}/photo",
            ['photo' => UploadedFile::fake()->image('pet.jpg')],
            $this->headers(),
        );

        $this->deleteJson("/api/v1/pets/{$pet->id}/photo", [], $this->headers())
            ->assertOk()
            ->assertJsonPath('data.photo_url', null);

        $this->assertNull($pet->fresh()->photo_url);
        Storage::disk('avatars')->assertMissing("pets/{$pet->id}/photo.webp");
    }

    /**
     * @return array<string, string>
     */
    private function headers(): array
    {
        return [
            'Authorization' => "Bearer {$this->token}",
            'X-Organization-ID' => (string) $this->org->id,
        ];
    }

    private function memberWithRole(string $roleSlug): User
    {
        $user = User::factory()->create();
        $roleId = Role::query()->where('slug', $roleSlug)->firstOrFail()->id;
        $user->organizations()->attach($this->org->id, ['role_id' => $roleId]);

        return $user;
    }
}
