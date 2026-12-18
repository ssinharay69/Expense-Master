# frozen_string_literal: true

module Admin
  # Controller for managing dashboards in the admin panel.
  class DashboardsController < ApplicationController
    before_action :authenticate_admin
    before_action :find_expense, only: %i[approved reject rejected]

    include Admin::DashboardsHelper
    include NotificationsHelper

    def index
      @expenses = Expense.order(created_at: :desc).includes([:attachment_attachment])
    end

    # PUT from the "Approve" link (data-turbo-method). Answers with approved.turbo_stream.erb.
    def approved
      @expense.approved!
      send_expense_status_update_notification(Current.user, @expense)
      send_flash(Current.user, { success: 'Expense approved successfully.' })
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_dashboards_path, status: :see_other }
      end
    end

    # GET from the "Reject" link, inside the "rejection_modal" frame.
    def reject; end

    # PUT from the rejection form inside the modal frame.
    def rejected
      if @expense.update(status: 'rejected', rejection_reason: params[:expense][:rejection_reason])
        handle_valid_reason
      else
        # 422 tells Turbo the submit failed, so it shows the re-rendered form with errors.
        render :reject, status: :unprocessable_entity
      end
    end

    private

    def find_expense
      @expense = Expense.find(params[:id])
    end

    def handle_valid_reason
      send_expense_status_update_notification(Current.user, @expense)
      send_flash(Current.user, { danger: 'Expense rejected successfully' })
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_dashboards_path, status: :see_other }
      end
    end
  end
end
