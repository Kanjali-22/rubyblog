class HomeController < ApplicationController
  allow_unauthenticated_access

  def index
    @featured_posts = Post.published
      .includes(:user, :category, featured_image_attachment: :blob)
      .latest.limit(3)
    @categories = Category.order(:name)
  end
end