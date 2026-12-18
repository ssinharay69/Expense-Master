# rubocop:disable all

require 'rails_helper'

# Controller specs don't render templates, so a broken view (like calling
# Category.collect instead of Category.all.collect) slipped through. These view
# specs render the budget pages that list this organisation's categories.
RSpec.describe 'users/budgets', type: :view do
  let(:user) { create(:user) }

  before do
    create(:category, name: 'Travel')
    allow(Current).to receive(:user).and_return(user)
  end

  it 'the new-budget form lists the categories' do
    assign(:budget, Budget.new)
    render partial: 'users/budgets/form'
    expect(rendered).to include('Travel')
  end

  it 'the budget filters list the categories' do
    assign(:budgets, Budget.none)
    render partial: 'users/budgets/filters'
    expect(rendered).to include('Travel')
  end
end
