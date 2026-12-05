# Enforce Single Public Entrypoint (`call`) on Service Classes

## Why

Service objects tend to degrade into unfocused utility bags once engineers start adding extra public methods (`InvoiceService#send_email`, `InvoiceService#recalculate`, etc.). Enforcing that service classes only expose `call` / `self.call` (and `initialize`) keeps each service single-purpose and makes callers predictable.

## Examples

```ruby
# bad
class PublishInvoiceService
  def call
    send_email
  end

  def send_email
  end
end

# good
class PublishInvoiceService
  def self.call(invoice)
    new(invoice).call
  end

  def initialize(invoice)
    @invoice = invoice
  end

  def call
    send_email
  end

  private

  def send_email
  end
end
```

## Setup

1. Copy [`cop.rb`](cop.rb) to `lib/rubocop/cop/custom/single_public_method_service.rb`.
2. Scope it strictly to your service classes in `.rubocop.yml`:

```yaml
require:
  - ./lib/rubocop/cop/custom/single_public_method_service

Custom/SinglePublicMethodService:
  Enabled: true
  Include:
    - app/services/**/*.rb
```

## Customization ideas

- Change `ALLOWED_PUBLIC_METHODS` if your team uses `execute`, `perform`, or `run` instead of `call`.
- Also flag `private def ...` inline visibility styles if your codebase uses them.
