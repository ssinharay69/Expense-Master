# frozen_string_literal: true

# Users live only in the shared `public` schema, but these tables exist once per
# organisation schema. Their foreign keys pointed at `users` inside the same schema,
# which is always empty, so every insert failed once requests really switched tenants.
#
# Trade-off: we drop the database-level check and rely on `belongs_to :user`
# (required by default) plus `dependent: :destroy` on User. A cross-schema foreign key
# to public.users is possible in Postgres, but schema.rb cannot express it, and
# Apartment builds every new tenant from schema.rb.
class RemoveTenantForeignKeysToUsers < ActiveRecord::Migration[6.1]
  TABLES = %i[budgets expenses notifications wallets].freeze

  def change
    TABLES.each do |table|
      remove_foreign_key table, :users
    end
  end
end
