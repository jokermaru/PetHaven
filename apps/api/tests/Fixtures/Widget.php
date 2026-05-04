<?php

declare(strict_types=1);

namespace Tests\Fixtures;

use App\Tenancy\BelongsToTenant;
use Illuminate\Database\Eloquent\Model;

/**
 * Fixture model used solely by the tenancy test suite to prove the
 * {@see BelongsToTenant} trait behaves correctly. Lives under
 * `tests/Fixtures/` so it isn't autoloaded as application code.
 *
 * The matching `widgets` table is created by
 * {@see \Tests\Feature\Tenancy\TenancyScopingTest::setUp()}.
 */
class Widget extends Model
{
    use BelongsToTenant;

    protected $table = 'widgets';

    protected $fillable = [
        'name',
        'organization_id',
    ];
}
