# frozen_string_literal: true

module Admin
  # Controller for managing users in the admin panel.
  class UsersController < ApplicationController
    before_action :authenticate_admin
    before_action :set_user, only: [:destroy]

    include NotificationsHelper

    def index
      @users = User.order(created_at: :desc).get_non_admin_users(Current.user[:organization_id])
    end

    # Rendered into the "add_user_form" frame on the index page.
    def new
      @user = User.new
    end

    def create
      if valid_email? && invitation_sent_successfully?
        handle_successful_invitation
      else
        render :new, status: :unprocessable_entity
      end
    end

    def destroy
      send_flash(Current.user, { danger: "#{@user.email} has been removed!" }) if @user.destroy
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_users_path, status: :see_other }
      end
    end

    private

    def invitation_sent_successfully?
      @user = User.create_user(@user)
      @user.valid? && @user.save
    end

    def send_invitation_email
      UserMailer.with(user: @user).invitation_email.deliver_later
    end

    def set_user
      @user = User.find(params[:id])
    end

    def valid_email?
      @user = Current.user.organization.users.new(email: params[:user][:email])
      @user.errors[:email].empty? unless @user.valid?
    end

    def handle_successful_invitation
      send_flash(Current.user, { success: "Invitation sent to #{params[:user][:email]}!" })
      send_invitation_email
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_users_path, status: :see_other }
      end
    end
  end
end
