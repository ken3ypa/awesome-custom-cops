# Testing Recipes

Custom cops that prevent flaky specs, slow tests, and brittle migration specs in RSpec / Minitest suites.

## Recipes

| Recipe | What it prevents | Code |
|---|---|---|
| [`no_factory_bot_in_migration_specs`](no_factory_bot_in_migration_specs/) | Migration specs breaking later due to FactoryBot coupling to current models | [`cop.rb`](no_factory_bot_in_migration_specs/cop.rb) · [`spec`](no_factory_bot_in_migration_specs/cop_spec.rb) |
| [`no_sleep_in_specs`](no_sleep_in_specs/) | Slow, timing-flaky specs caused by hardcoded `sleep` calls | [`cop.rb`](no_sleep_in_specs/cop.rb) · [`spec`](no_sleep_in_specs/cop_spec.rb) |

## Ideas welcome (open for PRs)

- Disallow mocking background job enqueuing in specs (inspired by Discourse [`Discourse/NoMockingJobs`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/no_mocking_jobs.rb))
- Enforce safe time equality matchers to avoid sub-second DB precision flakes (inspired by Discourse [`Discourse/TimeEqMatcher`](https://github.com/discourse/rubocop-discourse/blob/cf2d4fbb473b0f23bb805c851a1868d53957488d/lib/rubocop/cop/discourse/time_eq_matcher.rb))
