# Testing Recipes

Custom cops that cut down slow tests, timing flakes, and fragile migration specs.

## Recipes

| Recipe | What it catches | Code |
|---|---|---|
| [`no_factory_bot_in_migration_specs`](no_factory_bot_in_migration_specs/) | Migration specs calling FactoryBot instead of isolated table helpers | [`cop.rb`](no_factory_bot_in_migration_specs/cop.rb) · [`spec`](no_factory_bot_in_migration_specs/cop_spec.rb) |
| [`no_sleep_in_specs`](no_sleep_in_specs/) | Hardcoded `sleep` / `Kernel.sleep` calls in tests | [`cop.rb`](no_sleep_in_specs/cop.rb) · [`spec`](no_sleep_in_specs/cop_spec.rb) |

## Ideas welcome

- Disallow mocking background job enqueue calls in specs (see Discourse [`Discourse/NoMockingJobs`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/no_mocking_jobs.rb))
- Enforce time comparison matchers that tolerate sub-second DB rounding (see Discourse [`Discourse/TimeEqMatcher`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/time_eq_matcher.rb))
