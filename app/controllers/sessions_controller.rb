# frozen_string_literal: true

# Controller for handling user sessions (login and logout).
class SessionsController < ApplicationController
  skip_before_action :require_login
  before_action :load_user_from_token, only: %i[change_password update_password]
  before_action :new_user, only: %i[new forget_password]

  def new; end

  def create
    @user = User.new(email: login_params[:email])
    return handle_failed_login(@user.errors.full_messages.to_sentence) unless credentials_present?

    user = find_user_by_email
    if user&.authenticate(login_params[:password])
      handle_successful_login(user)
    else
      handle_failed_login('Invalid email/password combination')
    end
  end

  def destroy
    log_out
    # 303 See Other: Turbo sends this DELETE with fetch, and fetch only switches to GET
    # for the redirect when the status is 303.
    redirect_to root_path, success: 'Logged out successfully', status: :see_other
  end

  def forget_password; end

  def reset_password
    @user = User.find_by(email: forget_password_params[:email])
    if @user.present?
      generate_reset_password_token
      flash[:success] = 'A reset password link has been sent to your email'
      redirect_to root_path
    else
      flash[:danger] = 'The email entered is Invalid'
      render :forget_password, status: :unprocessable_entity
    end
  end

  def change_password; end

  def update_password
    if update_user_password
      flash[:success] = 'Your password has been reset'
      redirect_to login_path, status: :see_other
    else
      flash.now[:danger] = 'An error has occurred'
      render :change_password, status: :unprocessable_entity
    end
  end

  private

  # The reset link carries a signed, expiring user id. A tampered or expired
  # token gives nil, so send the user back to request a new link instead of crashing.
  def load_user_from_token
    @user = User.find_signed(params[:token], purpose: 'reset password')
    return if @user

    flash[:danger] = 'That reset link is invalid or has expired. Please request a new one.'
    redirect_to forget_password_path
  end

  # Adds "can't be blank" errors to @user so the form can show them under each field.
  def credentials_present?
    @user.errors.add(:email, :blank) if login_params[:email].blank?
    @user.errors.add(:password, :blank) if login_params[:password].blank?
    @user.errors.empty?
  end

  # Emails are unique case-insensitively, so look them up the same way.
  def find_user_by_email
    User.find_by('LOWER(email) = ?', login_params[:email].strip.downcase)
  end

  def handle_successful_login(user)
    log_in(user)
    redirect_to root_path, success: 'Successfully logged in'
  end

  def handle_failed_login(message)
    flash.now[:danger] = message
    render :new, status: :unprocessable_entity
  end

  def log_in(user)
    session[:user_id] = user.id
    cookies.signed[:user_id] = user.id
  end

  def log_out
    session.delete(:user_id)
    reset_session
    cookies.delete :user_id
  end

  def generate_reset_password_token
    token = @user.signed_id(purpose: 'reset password', expires_in: 24.hours)
    @user.update(reset_password_token: token, reset_password_sent_at: Time.now)
    UserMailer.with(user: @user).reset_password_email(token).deliver_later
  end

  # has_secure_password ignores a blank password on update, so without this check
  # an empty form would "succeed" and show "Your password has been reset".
  def update_user_password
    if change_password_params[:password].blank?
      @user.errors.add(:password, :blank)
      return false
    end

    @user.update(change_password_params)
  end

  def login_params
    params.require(:user).permit(:email, :password)
  end

  def forget_password_params
    params.require(:user).permit(:email)
  end

  def change_password_params
    params.require(:user).permit(:password, :password_confirmation)
  end

  def new_user
    @user = User.new
  end
end
