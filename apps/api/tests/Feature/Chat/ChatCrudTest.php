<?php

declare(strict_types=1);

namespace Tests\Feature\Chat;

use App\Events\MessageSent;
use App\Events\UserTyping;
use App\Services\ChatService;
use App\Models\Conversation;
use App\Models\Organization;
use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Event;
use Laravel\Sanctum\Sanctum;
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

    public function test_participant_can_broadcast_typing_indicator(): void
    {
        Event::fake([UserTyping::class]);

        $conversation = Conversation::query()->create([
            'organization_id' => $this->org->id,
            'created_by_user_id' => $this->sender->id,
        ]);
        $conversation->participants()->attach([
            $this->sender->id => ['organization_id' => $this->org->id],
            $this->recipient->id => ['organization_id' => $this->org->id],
        ]);

        $this->postJson(
            "/api/v1/conversations/{$conversation->id}/typing",
            ['is_typing' => true],
            $this->headers(),
        )->assertNoContent();

        Event::assertDispatched(UserTyping::class);
    }

    public function test_participant_can_list_active_typing_users(): void
    {
        $conversation = Conversation::query()->create([
            'organization_id' => $this->org->id,
            'created_by_user_id' => $this->sender->id,
        ]);
        $conversation->participants()->attach([
            $this->sender->id => ['organization_id' => $this->org->id],
            $this->recipient->id => ['organization_id' => $this->org->id],
        ]);

        $this->postJson(
            "/api/v1/conversations/{$conversation->id}/typing",
            ['is_typing' => true],
            $this->headers(),
        )->assertNoContent();

        $this->assertTrue(
            Cache::has("chat:typing:{$conversation->id}:{$this->sender->id}"),
        );

        $this->assertSame(
            [$this->sender->id],
            app(ChatService::class)->listTypingUserIds($conversation->id, $this->recipient),
        );

        Sanctum::actingAs($this->recipient);

        $this->getJson(
            "/api/v1/conversations/{$conversation->id}/typing",
            ['X-Organization-ID' => (string) $this->org->id],
        )
            ->assertOk()
            ->assertJsonPath('data.user_ids', [$this->sender->id]);
    }

    public function test_conversation_list_marks_unread_until_recipient_views_messages(): void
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
            ['body' => 'Unread hello'],
            $this->headers(),
        )->assertCreated();

        Sanctum::actingAs($this->recipient);

        $recipientHeaders = [
            'X-Organization-ID' => (string) $this->org->id,
        ];

        $this->getJson('/api/v1/conversations', $recipientHeaders)
            ->assertOk()
            ->assertJsonPath('data.0.id', $conversation->id)
            ->assertJsonPath('data.0.has_unread', true)
            ->assertJsonPath('data.0.unread_count', 1);

        $this->getJson(
            "/api/v1/conversations/{$conversation->id}/messages",
            $recipientHeaders,
        )->assertOk();

        $this->getJson('/api/v1/conversations', $recipientHeaders)
            ->assertOk()
            ->assertJsonPath('data.0.has_unread', false)
            ->assertJsonPath('data.0.unread_count', 0);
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

    public function test_contacts_can_be_added_by_username_and_listed_sorted_by_activity(): void
    {
        $this->recipient->update(['username' => 'chat_recipient']);

        $this->postJson(
            '/api/v1/conversations/contacts',
            ['username' => 'chat_recipient'],
            $this->headers(),
        )
            ->assertCreated()
            ->assertJsonPath('data.user.username', 'chat_recipient');

        $conversationId = $this->postJson(
            '/api/v1/conversations/contacts',
            ['username' => 'chat_recipient'],
            $this->headers(),
        )->json('data.conversation_id');

        $this->getJson('/api/v1/conversations/contacts?sort=added', $this->headers())
            ->assertOk()
            ->assertJsonPath('data.0.user.id', $this->recipient->id)
            ->assertJsonPath('data.0.conversation_id', $conversationId);
    }

    public function test_show_returns_conversation_with_participant_usernames(): void
    {
        $this->recipient->update(['username' => 'chat_recipient']);

        $conversation = Conversation::query()->create([
            'organization_id' => $this->org->id,
            'created_by_user_id' => $this->sender->id,
        ]);
        $conversation->participants()->attach([
            $this->sender->id => ['organization_id' => $this->org->id],
            $this->recipient->id => ['organization_id' => $this->org->id],
        ]);

        $this->getJson("/api/v1/conversations/{$conversation->id}", $this->headers())
            ->assertOk()
            ->assertJsonPath('data.participants.1.username', 'chat_recipient');
    }

    public function test_recipient_in_other_organization_can_receive_direct_messages_and_contacts(): void
    {
        $otherOrg = Organization::factory()->create();
        $sender = $this->sender;
        $sender->update(['username' => 'jok1']);
        $recipient = $this->memberInOrganization($otherOrg, 'jok2');

        $conversationId = $this->postJson(
            '/api/v1/conversations/contacts',
            ['username' => 'jok2'],
            $this->headers(),
        )
            ->assertCreated()
            ->json('data.conversation_id');

        $this->postJson(
            "/api/v1/conversations/{$conversationId}/messages",
            ['body' => 'Hello from jok1'],
            $this->headers(),
        )->assertCreated();

        Sanctum::actingAs($recipient);
        $recipientHeaders = [
            'X-Organization-ID' => (string) $otherOrg->id,
        ];

        $this->getJson('/api/v1/conversations', $recipientHeaders)
            ->assertOk()
            ->assertJsonPath('data.0.latest_message.body', 'Hello from jok1');

        $this->getJson('/api/v1/conversations/contacts', $recipientHeaders)
            ->assertOk()
            ->assertJsonPath('data.0.user.username', 'jok1')
            ->assertJsonPath('data.0.conversation_id', $conversationId);

        $this->getJson("/api/v1/conversations/{$conversationId}/messages", $recipientHeaders)
            ->assertOk()
            ->assertJsonPath('data.0.body', 'Hello from jok1');
    }

    public function test_contacts_can_be_added_across_organizations_by_username(): void
    {
        $otherOrg = Organization::factory()->create();
        $external = User::factory()->create(['username' => 'external_user']);
        $roleId = Role::query()->where('slug', 'owner')->firstOrFail()->id;
        $external->organizations()->attach($otherOrg->id, ['role_id' => $roleId]);

        $this->postJson(
            '/api/v1/conversations/contacts',
            ['username' => 'external_user'],
            $this->headers(),
        )
            ->assertCreated()
            ->assertJsonPath('data.user.username', 'external_user');
    }

    public function test_contact_suggestions_return_matching_usernames(): void
    {
        $this->recipient->update(['username' => 'chat_recipient']);
        User::factory()->create(['username' => 'chat_other']);

        $this->getJson('/api/v1/conversations/contacts/suggestions?q=chat', $this->headers())
            ->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.username', 'chat_other')
            ->assertJsonPath('data.1.username', 'chat_recipient');
    }

    public function test_store_contact_rejects_unknown_username(): void
    {
        $this->postJson(
            '/api/v1/conversations/contacts',
            ['username' => 'missing_user'],
            $this->headers(),
        )
            ->assertStatus(Response::HTTP_UNPROCESSABLE_ENTITY)
            ->assertJsonValidationErrors(['username']);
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
        return $this->memberInOrganization($this->org, null, $roleSlug);
    }

    private function memberInOrganization(
        Organization $organization,
        ?string $username = null,
        string $roleSlug = 'owner',
    ): User {
        $user = User::factory()->create([
            'username' => $username ?? 'user_'.fake()->unique()->numerify('######'),
        ]);
        $roleId = Role::query()->where('slug', $roleSlug)->firstOrFail()->id;

        $user->organizations()->attach($organization->id, ['role_id' => $roleId]);
        $user->forceFill(['current_organization_id' => $organization->id])->save();

        return $user->fresh();
    }
}
