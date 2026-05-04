<?php

declare(strict_types=1);

namespace Tests\Feature\Tenancy;

use App\Models\Organization;
use App\Tenancy\TenantManager;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Schema;
use RuntimeException;
use Tests\Fixtures\Widget;
use Tests\TestCase;

/**
 * Verifies the {@see \App\Tenancy\BelongsToTenant} trait behaves
 * correctly *without* needing a real tenant-owned aggregate (Pet,
 * Post, …) to exist yet. We use a tiny `widgets` table + fixture
 * model so the test is self-contained.
 */
class BelongsToTenantTraitTest extends TestCase
{
    use RefreshDatabase;

    private Organization $orgA;
    private Organization $orgB;

    protected function setUp(): void
    {
        parent::setUp();

        Schema::create('widgets', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('organization_id')
                ->constrained()
                ->cascadeOnDelete();
            $table->string('name');
            $table->timestamps();
        });

        $this->orgA = Organization::factory()->create();
        $this->orgB = Organization::factory()->create();
    }

    protected function tearDown(): void
    {
        Schema::dropIfExists('widgets');
        $this->app->make(TenantManager::class)->clear();

        parent::tearDown();
    }

    public function test_global_scope_filters_reads_to_current_tenant(): void
    {
        // Seed two widgets in different orgs (bypassing the scope
        // by setting organization_id explicitly while no tenant is set).
        Widget::create(['organization_id' => $this->orgA->id, 'name' => 'A1']);
        Widget::create(['organization_id' => $this->orgB->id, 'name' => 'B1']);

        $this->actAsTenant($this->orgA);

        $widgets = Widget::all();

        $this->assertCount(1, $widgets);
        $this->assertSame('A1', $widgets->first()->name);
    }

    public function test_scope_is_a_no_op_when_no_tenant_is_resolved(): void
    {
        Widget::create(['organization_id' => $this->orgA->id, 'name' => 'A1']);
        Widget::create(['organization_id' => $this->orgB->id, 'name' => 'B1']);

        // No tenant set on this request — both rows visible. This is
        // important for artisan jobs / system code that runs outside
        // any tenant context.
        $this->assertCount(2, Widget::all());
    }

    public function test_without_global_scope_bypasses_filtering(): void
    {
        Widget::create(['organization_id' => $this->orgA->id, 'name' => 'A1']);
        Widget::create(['organization_id' => $this->orgB->id, 'name' => 'B1']);

        $this->actAsTenant($this->orgA);

        $this->assertCount(2, Widget::withoutGlobalScope('tenant')->get());
    }

    public function test_creating_auto_fills_organization_id_from_current_tenant(): void
    {
        $this->actAsTenant($this->orgA);

        $widget = Widget::create(['name' => 'auto-filled']);

        $this->assertSame($this->orgA->id, $widget->organization_id);
    }

    public function test_explicit_organization_id_on_create_is_respected(): void
    {
        $this->actAsTenant($this->orgA);

        // Caller deliberately writes into orgB. The trait's auto-fill
        // does not overwrite an explicit value (this enables the seed
        // case at the top of this test class).
        $widget = Widget::create([
            'organization_id' => $this->orgB->id,
            'name' => 'explicit',
        ]);

        $this->assertSame($this->orgB->id, $widget->organization_id);
    }

    public function test_creating_without_tenant_and_without_explicit_id_throws(): void
    {
        // No tenant resolved, no organization_id supplied.
        $this->expectException(RuntimeException::class);
        $this->expectExceptionMessageMatches('/no tenant is resolved/');

        Widget::create(['name' => 'orphan']);
    }

    public function test_organization_relation_resolves_back_to_organization(): void
    {
        Widget::create(['organization_id' => $this->orgA->id, 'name' => 'A1']);

        $this->actAsTenant($this->orgA);

        $widget = Widget::first();

        $this->assertNotNull($widget);
        $this->assertSame($this->orgA->id, $widget->organization->id);
    }

    private function actAsTenant(Organization $org): void
    {
        $this->app->make(TenantManager::class)->set($org);
    }
}
