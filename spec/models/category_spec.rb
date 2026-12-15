# rubocop:disable all

require 'rails_helper'

RSpec.describe Category, type: :model do
  describe 'validations' do
    context 'with valid attributes' do
      it 'is valid' do
        category = build(:category)
        expect(category).to be_valid
      end
    end

    context 'with invalid attributes' do
      it 'is not valid without a name' do
        category = build(:category, name: nil)
        expect(category).not_to be_valid
        expect(category.errors[:name]).to include("Category name can't be blank")
      end

      it 'is not valid with a name less than 2 characters' do
        category = build(:category, name: 'a')
        expect(category).not_to be_valid
        expect(category.errors[:name]).to include('Category name must be between 2 and 50 characters')
      end

      it 'is not valid with a name exceeding 50 characters' do
        long_name = 'a' * 51
        category = build(:category, name: long_name)
        expect(category).not_to be_valid
        expect(category.errors[:name]).to include('Category name must be between 2 and 50 characters')
      end

      it 'is not valid with an invalid name format' do
        category = build(:category, name: 'Invalid@Name')
        expect(category).not_to be_valid
        expect(category.errors[:name]).to include('Category name is invalid')
      end

      it 'is not valid with a duplicate name within the same organization' do
        existing_category = create(:category)
        new_category = build(:category, name: existing_category.name)

        expect(new_category).not_to be_valid
        expect(new_category.errors[:name]).to include('Category name must be unique')
      end
    end
  end

  describe 'associations' do
    it 'can have many subcategories' do
      category = create(:category)
      subcategory1 = create(:subcategory, category:)
      subcategory2 = create(:subcategory, category:)
      expect(category.subcategories).to eq([subcategory1, subcategory2])
    end

    it 'can have many budgets' do
      category = create(:category)
      budget1 = create(:budget, category:)
      budget2 = create(:budget, category:)
      expect(category.budgets).to eq([budget1, budget2])
    end

    it 'can have many expenses' do
      category = create(:category)
      expense1 = create(:expense, category:)
      expense2 = create(:expense, category:)
      expect(category.expenses).to eq([expense1, expense2])
    end

    it "lives only in its own organisation's schema" do
      create(:category, name: 'Travel')
      other_organization = create(:organization)

      Apartment::Tenant.switch(other_organization.subdomain) do
        expect(Category.where(name: 'Travel')).to be_empty
        # Names only need to be unique inside one organisation.
        expect(build(:category, name: 'Travel')).to be_valid
      end
    end
  end
end
