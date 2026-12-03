module Admin
  class CategoriesController < ApplicationController
    before_action :require_admin
    before_action :set_category, only: %i[edit update destroy]

    def index
      @categories = Category.order(:name)
    end

    def new
      @category = Category.new
    end

    def create
      @category = Category.new(category_params)
      if @category.save
        redirect_to admin_categories_path, notice: "Category was created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @category.update(category_params)
        redirect_to admin_categories_path, notice: "Category was updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @category.destroy
        redirect_to admin_categories_path, notice: "Category was deleted."
      else
        redirect_to edit_admin_category_path(@category), alert: "This category is assigned to posts and cannot be deleted."
      end
    end

    private

    def require_admin
      head :forbidden unless current_user&.admin?
    end

    def set_category
      @category = Category.find_by!(slug: params[:slug])
    end

    def category_params
      params.require(:category).permit(:name, :description)
    end
  end
end