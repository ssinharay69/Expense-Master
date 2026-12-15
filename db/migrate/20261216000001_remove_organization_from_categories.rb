# frozen_string_literal: true

# Categories live inside each organisation's own schema now, so the schema itself
# says which organisation they belong to. Keeping organization_id as well would be a
# second, conflicting tenancy mechanism.
class RemoveOrganizationFromCategories < ActiveRecord::Migration[6.1]
  def change
    remove_reference :categories, :organization, foreign_key: true, index: true, null: false, type: :bigint
  end
end
