# frozen_string_literal: true

# Multi-tenancy with the Apartment gem: one Postgres schema per organisation.
#
# - Shared ("excluded") models always live in the `public` schema:
#   organisations (the list of tenants) and users (login happens before we know the tenant).
# - Every other table (categories, expenses, budgets, wallets, notifications,
#   ActiveStorage) exists once per organisation schema.
# - The schema is chosen per request in ApplicationController#switch_tenant, from the
#   logged-in user's organisation, not from the subdomain. Subdomains would need
#   wildcard DNS and cross-subdomain cookies once hosted.
Apartment.configure do |config|
  config.excluded_models = %w[Organization User]
  config.tenant_names = -> { Organization.pluck(:subdomain) }
end
