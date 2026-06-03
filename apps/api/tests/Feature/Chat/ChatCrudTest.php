<?php

declare(strict_types=1);

namespace Tests\Feature\Chat;

use App\Events\MessageSent;
use App\Models\Conversation;
use App\Models\Organization;
use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Event;
use Symfony\Component\HttpFoundation\Response;
use Tests\TestCase;

class ChatCrudTest extends TestCase
{
    use RefreshDatabase;

    private Organization $org;
    private User $sender;
    private User $recipient;
    private string $token;

    protected function setUp(): void
    {
        parent::setUp();

        $this->org = Organization::factory()->create();
        $this->sender = $this->memberWithRole('owner');
        $this->recipient = $this->memberWithRole('admin');
        $this->token = $this->sender->createToken('chat-crud')->plainTextToken;
    }

    public function test_store_conversation_creates_participants_and_initial_message(): void
    {
        Event::fake([MessageSent::class]);

        $response = $this->postJson(
            '/api/v1/conversations',
            [
                'participant_user_ids' => [$this->recipient->id],
                'initial_message' => 'Hello from chat.',
            ],
            $this->headers(),
        );

        $response
            ->assertStatus(Response::HTTP_CREATED)
            ->assertJsonPath('data.organization_id', $this->org->id)
            ->assertJsonPath('data.created_by_user_id', $this->sender->id);

        $conversationId = $response->json('data.id');

        $this->assertDatabaseHas('conversation_participants', [
            'conversation_id' => $conversationId,
            'organization_id' => $this->org->id,
            'user_id' => $this->sender->id,
        ]);
        $this->assertDatabaseHas('conversation_participants', [
            'conversation_id' => $conversationId,
            'organization_id' => $this->org->id,
            'user_id' => $this->recipient->id,
        ]);
        $this->assertDatabaseHas('messages', [
            'conversation_id' => $conversationId,
            'sender_user_id' => $this->sender->id,
            'body' => 'Hello from chat.',
        ]);

        Event::assertDispatched(MessageSent::class);
    }

    public function test_index_returns_only_conversations_for_current_participant(): void
    {
        $visible = Conversation::query()->create([
            'organization_id' => $this->org->id,
            'created_by_user_id' => $this->sender->id,
        ]);
        $visible->participants()->attach([
            $this->sender->id => ['organization_id' => $this->org->id],
            $this->recipient->id => ['organization_id' => $this->org->id],
        ]);

        $hidden = Conversation::query()->create([
            'organization_id' => $this->org->id,
            'created_by_user_id' => $this->recipient->id,
        ]);
        $hidden->participants()->attach([
            $this->recipient->id => ['organization_id' => $this->org->id],
        ]);

        $this->getJson('/api/v1/conversations', $this->headers())
            ->assertOk()
            ->assertJsonPath('meta.total', 1)
            ->assertJsonPath('data.0.id', $visible->id);
    }

    public function test_participant_can_send_and_list_messages(): void
    {
        Event::fake([MessageSent::class]);

        $conversation = Conversation::query()->create([
            'organization_id' => $this->org->id,
            'created_by_user_id' => $this->sender->id,
        ]);
        $conversation->participants()->attach([
            $this->sender->id => ['organization_id' => $this->org->id],
            $this->recipient->id => ['organization_id' => $this->org->id],
        ]);

        $this->postJson(
            "/api/v1/conversations/{$conversation->id}/messages",
            ['body' => 'Message body'],
            $this->headers(),
        )
            ->assertStatus(Response::HTTP_CREATED)
            ->assertJsonPath('data.body', 'Message body')
            ->assertJsonPath('data.sender_user_id', $this->sender->id);

        Event::assertDispatched(MessageSent::class);

        $this->getJson("/api/v1/conversations/{$conversation->id}/messages", $this->headers())
            ->assertOk()
            ->assertJsonPath('meta.total', 1)
            ->assertJsonPath('data.0.body', 'Message body');
    }

    public function test_non_participant_gets_404_for_messages(): void
    {
        $conversation = Conversation::query()->create([
            'organization_id' => $this->org->id,
            'created_by_user_id' => $this->recipient->id,
        ]);
        $conversation->participants()->attach([
            $this->recipient->id => ['organization_id' => $this->org->id],
        ]);

        $this->getJson("/api/v1/conversations/{$conversation->id}/messages", $this->headers())
            ->assertStatus(Response::HTTP_NOT_FOUND);
    }

    public function test_store_conversation_rejects_non_member_participant(): void
    {
        $stranger = User::factory()->create();

        $this->postJson(
            '/api/v1/conversations',
            ['participant_user_ids' => [$stranger->id]],
            $this->headers(),
        )
            ->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY)
            ->assertJsonValidationErrors(['participant_user_ids']);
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
