# frozen_string_literal: true

# Every example runs inside one test organisation's schema, the same way a real
# request runs inside the logged-in user's schema (see ApplicationController#switch_tenant).
#
# - TestTenant.organization is created in `public` before each example.
# - Its schema is made current, so factories for tenant tables (categories, expenses, ...)
#   write into it, and requests by its users switch to that same schema.
# - The user factory defaults to this organisation.
# Transactional fixtures roll the schema back after each example, because Postgres DDL
# runs inside the transaction too.
module TestTenant
  class << self
    attr_accessor :organization
  end
end

module TenantHelpers
  def test_organization
    TestTenant.organization
  end
end

RSpec.configure do |config|
  config.include TenantHelpers

  config.before do
    TestTenant.organization = FactoryBot.create(:organization)
    Apartment::Tenant.switch!(TestTenant.organization.subdomain)
  end

  config.after do
    Apartment::Tenant.reset
    TestTenant.organization = nil
  end
end
