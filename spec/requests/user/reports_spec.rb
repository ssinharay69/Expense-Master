# rubocop:disable all

require 'rails_helper'

RSpec.describe Users::ReportsController, type: :controller do
  let(:user) { create(:user) }
  let(:category) { create(:category, name: 'Travel') }

  before { session[:user_id] = user.id }

  describe 'GET #index' do
    it 'sums only approved expenses, per year and per category' do
      create(:expense, user:, category:, date: Date.new(2025, 3, 1), amount: 800, status: :approved)
      create(:expense, user:, category:, date: Date.new(2026, 3, 1), amount: 1000, status: :approved)
      create(:expense, user:, category:, date: Date.new(2026, 4, 1), amount: 50, status: :pending)

      get :index

      expect(assigns(:yearly_data).transform_keys(&:to_s).transform_values(&:to_i))
        .to eq('2025' => 800, '2026' => 1000)
      expect(assigns(:category_data).transform_values(&:to_i)).to eq('Travel' => 1800)
      expect(response).to render_template(:index)
    end
  end
end
