module Admin
  class CommentsController < ApplicationController
    before_action :require_admin
    before_action :set_comment, only: %i[approve reject destroy]

    def index
      @status = Comment::STATUSES.include?(params[:status]) ? params[:status] : "pending"
      @comments = Comment.includes(:post, :user).where(status: @status).order(created_at: :desc)
    end

    def approve
      moderate("approved", "Comment approved.")
    end

    def reject
      moderate("rejected", "Comment rejected.")
    end

    def destroy
      if @comment.destroy
        redirect_to admin_comments_path(status: params[:status]), notice: "Comment deleted."
      else
        redirect_to admin_comments_path(status: params[:status]), alert: "The comment could not be deleted."
      end
    end

    private

    def require_admin
      head :forbidden unless current_user&.admin?
    end

    def set_comment
      @comment = Comment.find(params[:id])
    end

    def moderate(status, success_message)
      if @comment.update(status: status)
        redirect_to admin_comments_path(status: params[:status]), notice: success_message
      else
        redirect_to admin_comments_path(status: params[:status]), alert: "The comment status could not be changed."
      end
    end
  end
end