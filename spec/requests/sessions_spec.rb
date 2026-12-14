# rubocop:disable all

require 'rails_helper'

RSpec.describe SessionsController, type: :controller do
  
  let(:user) { create(:user) }

  describe 'GET #new' do
    it 'renders the new template' do
      get :new
      expect(response).to render_template(:new)
    end
  end

  describe 'POST #create' do
    context 'with valid params' do
      it 'redirects to root_path' do
        post :create, params: { user: { email: user.email, password: PASSWORD } }
        expect(response).to redirect_to(root_path)
      end

      it 'logs in the user' do
        expect(controller).to receive(:log_in).with(user)
        post :create, params: { user: { email: user.email, password: PASSWORD } }
      end
    end

    context 'with invalid params' do
      it 'renders the new template' do
        post :create, params: { user: { email: '', password: '' } }
        expect(response).to render_template(:new)
      end

      it 'displays an error message' do
        post :create, params: { user: { email: '', password: '' } }
        expect(flash[:danger]).to include("Email can't be blank")
      end
    end
  end

  describe 'DELETE #destroy' do
    it 'redirects to root_path' do
      delete :destroy
      expect(response).to redirect_to(root_path)
    end

    it 'logs out the user' do
      expect(controller).to receive(:log_out)
      delete :destroy
    end
  end

  describe 'GET #forget_password' do
    it 'renders the forget_password template' do
      get :forget_password
      expect(response).to render_template(:forget_password)
    end
  end

  describe 'POST #reset_password' do
    context 'with valid email' do
      it 'redirects to root_path' do
        post :reset_password, params: { user: { email: user.email } }
        expect(response).to redirect_to(root_path)
      end

      it 'stores when the reset was requested and emails a reset link' do
        expect do
          post :reset_password, params: { user: { email: user.email } }
        end.to have_enqueued_mail(UserMailer, :reset_password_email)
        expect(user.reload.reset_password_sent_at).to be_present
      end
    end

    context 'with invalid email' do
      it 'renders the forget_password template' do
        post :reset_password, params: { user: { email: 'invalid@example.com' } }
        expect(response).to render_template(:forget_password)
      end

      it 'displays an error message' do
        post :reset_password, params: { user: { email: 'invalid@example.com' } }
        expect(flash[:danger]).to include('The email entered is Invalid')
      end
    end
  end

  describe 'GET #change_password' do
    it 'renders the change_password template for a valid token' do
      get :change_password, params: { token: user.signed_id(purpose: 'reset password', expires_in: 24.hours) }
      expect(response).to render_template(:change_password)
    end

    it 'redirects to forgot password for an invalid or expired token' do
      get :change_password, params: { token: 'not-a-real-token' }
      expect(response).to redirect_to(forget_password_path)
      expect(flash[:danger]).to eq('That reset link is invalid or has expired. Please request a new one.')
    end
  end

  describe 'PATCH #update_password' do
    let(:token) { user.signed_id(purpose: 'reset password', expires_in: 24.hours) }

    context 'with valid params' do
      before do
        patch :update_password, params: { token:, user: { password: 'New_password123', password_confirmation: 'New_password123' } }
      end

      it 'redirects to login_path with a success message' do
        expect(response).to redirect_to(login_path)
        expect(flash[:success]).to include('Your password has been reset')
      end

      it 'changes the password' do
        expect(user.reload.authenticate('New_password123')).to be_truthy
      end
    end

    context 'with invalid params' do
      before do
        patch :update_password, params: { token:, user: { password: '', password_confirmation: '' } }
      end

      it 'renders the change_password template with an error' do
        expect(response).to render_template(:change_password)
        expect(flash[:danger]).to be_present
      end
    end

    context 'with an invalid token' do
      it 'does not crash and redirects to forgot password' do
        patch :update_password, params: { token: 'bad', user: { password: 'New_password123', password_confirmation: 'New_password123' } }
        expect(response).to redirect_to(forget_password_path)
      end
    end
  end
end
