<?php

namespace Tests;

use Illuminate\Foundation\Testing\TestCase as BaseTestCase;

abstract class TestCase extends BaseTestCase
{
    /**
     * Run database seeders before every feature test.
     *
     * RBAC reference data (roles, permissions, role_permissions) is
     * required for any test that touches the membership pivot. Seeding
     * is fast (~10 rows total via firstOrCreate) and keeps tests
     * focused on behaviour, not setup.
     */
    protected bool $seed = true;
}
