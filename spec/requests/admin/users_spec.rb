# rubocop:disable all

require 'rails_helper'

RSpec.describe Admin::UsersController, type: :controller do
  let(:organization) { test_organization }
  let(:admin_user) { create(:user, organization: , is_admin?: true) } # Assuming you have a User model and FactoryBot set up
  let(:user) { create(:user, organization:, is_admin?: false) } # Assuming you have a User model and FactoryBot set up

  before { allow(controller).to receive(:authenticate_admin).and_return(true) }

  describe 'GET #index' do
    it 'assigns users and renders the index template' do
      allow(Current).to receive(:user).and_return(admin_user)
      users = [user]

      get :index

      expect(assigns(:users)).to eq(users)
      expect(response).to render_template(:index)
    end
  end

  describe 'GET #new' do
    it 'assigns a new user and renders the form frame' do
      allow(Current).to receive(:user).and_return(admin_user)

      get :new

      expect(assigns(:user)).to be_a_new(User)
      expect(response).to render_template('admin/users/new')
    end
  end

  describe 'POST #create' do
    context 'with a valid email' do
      it 'creates a new user, sends invitation email, and redirects to admin_users_path' do
        allow(Current).to receive(:user).and_return(admin_user)
        allow(UserMailer).to receive_message_chain(:with, :invitation_email, :deliver_later)
        allow(controller).to receive(:send_flash)

        expect do
          post :create, params: { user: { email: 'newuser@example.com' } }
        end.to change(User, :count).by(1)
        # The success message is pushed live over ActionCable, not via the flash.
        expect(controller).to have_received(:send_flash).with(admin_user, { success: 'Invitation sent to newuser@example.com!' })
        expect(response).to redirect_to(admin_users_path)
        expect(UserMailer).to have_received(:with).once
      end
    end

    context 'with an invalid email' do
      it 're-renders the form with 422' do
        allow(Current).to receive(:user).and_return(admin_user)
        allow(controller).to receive(:valid_email?).and_return(false)

        post :create, params: { user: { email: '' } }

        expect(response).to render_template('admin/users/new')
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe 'DELETE #destroy' do
    it 'destroys the user, sends notification, and answers with a turbo stream' do
      allow(Current).to receive(:user).and_return(admin_user)
      allow(controller).to receive(:send_flash)

      user # create before counting
      expect do
        delete :destroy, params: { id: user.id }, format: :turbo_stream
      end.to change(User, :count).by(-1)
      expect(controller).to have_received(:send_flash).once
      expect(response).to render_template('admin/users/destroy')
    end
  end

  # You can add more test cases as needed for other controller actions or scenarios.
end
