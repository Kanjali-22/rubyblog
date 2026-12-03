module Admin
  class DashboardController < ApplicationController
    before_action :require_admin

    def show
      @user_count = User.count
      @post_count = Post.count
      @draft_posts = Post.where(status: "draft").latest
    end

    private

    def require_admin
      head :forbidden unless current_user&.admin?
    end
  end
end