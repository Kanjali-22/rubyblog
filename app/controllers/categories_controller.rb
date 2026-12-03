class CategoriesController < ApplicationController
  allow_unauthenticated_access

  def index
    @categories = Category.order(:name)
  end

  def show
    @category = Category.find_by!(slug: params[:slug])
    @posts = @category.posts.published
      .includes(:user, :category, featured_image_attachment: :blob)
      .latest
  end
end