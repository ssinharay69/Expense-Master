# rubocop:disable all

require 'rails_helper'

# Tests ApplicationController's before_actions through a tiny anonymous controller,
# so we check behaviour (what a request gets back) rather than private method calls.
RSpec.describe ApplicationController, type: :controller do
  controller do
    before_action :authenticate_admin, only: :admin_only
    before_action :authenticate_user, only: :staff_only

    def index = render(plain: Current.user&.id.to_s)
    def admin_only = head(:ok)
    def staff_only = head(:ok)
  end

  before do
    routes.draw do
      get 'index' => 'anonymous#index'
      get 'admin_only' => 'anonymous#admin_only'
      get 'staff_only' => 'anonymous#staff_only'
      get 'not_found' => 'errors#not_found'
      root to: 'anonymous#index'
    end
  end

  let(:organization) { test_organization }
  let(:admin) { create(:user, organization:, is_admin?: true) }
  let(:staff) { create(:user, organization:, is_admin?: false) }

  describe 'set_current_user' do
    it 'sets Current.user from the session' do
      session[:user_id] = staff.id
      get :index
      expect(response).to have_http_status(:ok)
      # Rails 7 resets Current after each request, so the action reports what it saw.
      expect(response.body).to eq(staff.id.to_s)
    end
  end

  describe 'require_login' do
    it 'redirects to root with a message when nobody is logged in' do
      get :index
      expect(response).to redirect_to(root_path)
      expect(flash[:danger]).to eq('Please login to access the application.')
    end

    it 'redirects when the session points at a deleted user' do
      session[:user_id] = -1
      get :index
      expect(response).to redirect_to(root_path)
    end
  end

  describe 'authenticate_admin' do
    it 'lets an admin through' do
      session[:user_id] = admin.id
      get :admin_only
      expect(response).to have_http_status(:ok)
    end

    it 'sends staff to the not found page' do
      session[:user_id] = staff.id
      get :admin_only
      expect(response).to redirect_to(not_found_path)
    end
  end

  describe 'authenticate_user' do
    it 'lets staff through' do
      session[:user_id] = staff.id
      get :staff_only
      expect(response).to have_http_status(:ok)
    end

    it 'sends an admin to the not found page' do
      session[:user_id] = admin.id
      get :staff_only
      expect(response).to redirect_to(not_found_path)
    end
  end

  it 'sets no-cache headers so the back button cannot show pages after logout' do
    session[:user_id] = staff.id
    get :index
    expect(response.headers['Cache-Control']).to include('no-store')
  end
end
