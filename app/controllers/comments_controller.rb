class CommentsController < ApplicationController
  before_action :set_published_post

  def create
    @comment = @post.comments.build(comment_params)
    @comment.user = current_user
    @comment.status = "pending"

    if @comment.save
      redirect_to post_path(@post, anchor: "comments"), notice: "Your comment was submitted for review.", status: :see_other
    else
      @related_posts = Post.published
        .includes(:user, :category, featured_image_attachment: :blob)
        .where.not(id: @post.id).latest.limit(3)
      @approved_comments = @post.comments.approved.includes(:user).order(:created_at)
      render "posts/show", status: :unprocessable_entity
    end
  end

  private

  def set_published_post
    @post = Post.published.find_by!(slug: params[:post_slug])
  end

  def comment_params
    params.require(:comment).permit(:content)
  end
end