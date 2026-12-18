# frozen_string_literal: true

module Admin
  # Controller for managing categories in the admin panel.
  #
  # Hotwire flow (replaces the old remote: true + .js.erb responses):
  # - create/update/destroy answer with a Turbo Stream (*.turbo_stream.erb), which
  #   tells the browser which DOM ids to prepend/replace/remove.
  # - edit renders an HTML page whose turbo-frame matches the category header,
  #   so Turbo swaps only that header for the edit form.
  # - Failed saves return 422 so Turbo knows to show the re-rendered form.
  class CategoriesController < ApplicationController
    before_action :authenticate_admin
    before_action :set_categories, only: [:index]
    before_action :set_category, only: %i[edit update destroy]

    include NotificationsHelper

    def index
      @category = Category.new
    end

    def create
      @category = Category.new(category_params)
      if @category.save
        send_flash(Current.user, { success: 'Category successfully created.' })
        respond_to do |format|
          format.turbo_stream
          format.html { redirect_to admin_categories_path, status: :see_other }
        end
      else
        render_invalid(:error_create)
      end
    end

    def edit; end

    def update
      if @category.update(category_params)
        send_flash(Current.user, { success: 'Category updated successfully.' })
        respond_to do |format|
          format.turbo_stream
          format.html { redirect_to admin_categories_path, status: :see_other }
        end
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      send_flash(Current.user, { danger: 'Category destroyed successfully.' }) if @category.destroy
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_categories_path, status: :see_other }
      end
    end

    private

    def set_category
      @category = Category.find(params[:id])
    end

    def category_params
      params.require(:category).permit(:name)
    end

    def set_categories
      @categories = Category.order(created_at: :desc).includes(:subcategories)
    end

    def render_invalid(stream_template)
      respond_to do |format|
        format.turbo_stream { render stream_template, status: :unprocessable_entity }
        format.html do
          set_categories
          render :index, status: :unprocessable_entity
        end
      end
    end
  end
end
