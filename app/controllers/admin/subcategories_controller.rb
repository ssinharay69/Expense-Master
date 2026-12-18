# frozen_string_literal: true

module Admin
  # Controller for managing subcategories in the admin panel.
  # new/edit render a turbo-frame (inline form); create/update/destroy answer
  # with Turbo Streams; failed saves re-render the form with 422.
  class SubcategoriesController < ApplicationController
    before_action :authenticate_admin, except: :index
    before_action :set_category
    before_action :set_subcategory, only: %i[edit update destroy]

    include NotificationsHelper

    # JSON is used by subcategory_select_controller.js on the expense and budget forms.
    def index
      @subcategories = @category.subcategories
      respond_to do |format|
        format.html { render @subcategories }
        format.json { render json: @subcategories }
      end
    end

    def new
      @subcategory = @category.subcategories.build
    end

    def create
      @subcategory = @category.subcategories.new(subcategory_params)
      if @subcategory.save
        send_flash(Current.user, { success: 'Successfully created subcategory.' })
        respond_with_stream
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @subcategory.update(subcategory_params)
        send_flash(Current.user, { success: 'Successfully updated subcategory.' })
        respond_with_stream
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      send_flash(Current.user, { danger: 'Subcategory has been deleted' }) if @subcategory.destroy
      respond_with_stream
    end

    private

    def set_category
      @category = Category.find(params[:category_id])
    end

    def set_subcategory
      @subcategory = @category.subcategories.find(params[:id])
    end

    def subcategory_params
      params.require(:subcategory).permit(:name)
    end

    def respond_with_stream
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_categories_path, status: :see_other }
      end
    end
  end
end
