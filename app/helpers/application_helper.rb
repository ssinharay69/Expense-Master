# frozen_string_literal: true

# Contains helper methods for the application.
module ApplicationHelper
  # Returns the count of unread notifications for a given user.
  def unread_notification_count(user)
    Notification.unread_count(user.id)
  end

  def update_invalid_route(value)
    @invalid_route = value
  end

  def invalid_route?
    @invalid_route ||= false
  end

  def get_category_name(id)
    Category.find_by(id:)&.name
  end

  def get_subcategory_name(id)
    Subcategory.find_by(id:)&.name
  end

  # Side navbar link classes; the link for the current page is highlighted.
  def side_nav_link_class(path)
    current_page?(path) ? 'panel-block gap-5 is-active text-primary font-bold' : 'panel-block gap-5'
  end
end
