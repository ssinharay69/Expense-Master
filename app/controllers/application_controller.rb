# frozen_string_literal: true

# ApplicationController is the base controller for the application.
class ApplicationController < ActionController::Base
  include ApplicationHelper

  add_flash_types :info, :error, :success

  before_action :set_current_user, :require_login, :set_no_cache
  # Runs after the before_actions above, so Current.user is known.
  around_action :switch_tenant

  private

  def set_current_user
    Current.user = session[:user_id] ? User.find_by(id: session[:user_id]) : nil
  end

  # Points Postgres at the logged-in user's organisation schema for this request only.
  # Apartment::Tenant.switch resets to `public` when the block ends, even if the action raises.
  # Logged-out pages (login, signup, password reset) only touch public tables, so they stay in public.
  def switch_tenant(&)
    return yield unless Current.user

    Apartment::Tenant.switch(Current.user.organization.subdomain, &)
  end

  def require_login
    return if Current.user

    flash[:danger] = 'Please login to access the application.'
    redirect_to root_path
  end

  def authenticate_admin
    authenticate_role({ is_admin?: true })
  end

  def authenticate_user
    authenticate_role({ is_admin?: false })
  end

  def authenticate_role(role)
    return unless Current.user&.is_admin? != role[:is_admin?]

    update_invalid_route(true)
    redirect_to not_found_path
  end

  def set_no_cache
    response.headers['Cache-Control'] = 'no-cache, no-store, max-age=0, must-revalidate'
    response.headers['Pragma'] = 'no-cache'
    response.headers['Expires'] = '-1'
  end
end
