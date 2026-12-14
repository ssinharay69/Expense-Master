# rubocop:disable all

require 'rails_helper'

# These specs exercise the real before_actions (require_login, authenticate_admin)
# by logging in through the session, instead of stubbing the guards away.
RSpec.describe Admin::AdminsController, type: :controller do
  let(:organization) { create(:organization) }

  describe 'GET #index' do
    context 'when an admin user is logged in' do
      it 'redirects to admin_dashboards_path' do
        session[:user_id] = create(:user, organization:, is_admin?: true).id

        get :index

        expect(response).to redirect_to(admin_dashboards_path)
      end
    end

    context 'when a staff (non-admin) user is logged in' do
      it 'redirects to the not found page' do
        session[:user_id] = create(:user, organization:, is_admin?: false).id

        get :index

        expect(response).to redirect_to(not_found_path)
      end
    end

    context 'when nobody is logged in' do
      it 'redirects to the root (login) page with a message' do
        get :index

        expect(response).to redirect_to(root_path)
        expect(flash[:danger]).to eq('Please login to access the application.')
      end
    end
  end
end
