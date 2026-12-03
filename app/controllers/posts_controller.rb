class PostsController < ApplicationController
  allow_unauthenticated_access only: %i[index show]
  before_action :set_post, only: %i[edit update destroy]
  before_action :load_categories, only: %i[new create edit update]

  def index
    @categories = Category.order(:name)
    @posts = Post.published
      .includes(:user, :category, featured_image_attachment: :blob)
      .latest
  end

  def show
    @post = Post.includes(:user, :category, featured_image_attachment: :blob).find_by!(slug: params[:slug])
    authorize_post! unless @post.published? && @post.published_at.present?
    @related_posts = Post.published
      .includes(:user, :category, featured_image_attachment: :blob)
      .where.not(id: @post.id).latest.limit(3)

    if @post.published? && @post.published_at.present?
      @approved_comments = @post.comments.approved.includes(:user).order(:created_at)
      @comment = current_user ? @post.comments.build(user: current_user) : nil
    else
      @approved_comments = []
      @comment = nil
    end
  end

  def new
    @post = current_user.posts.build(status: "draft")
  end

  def create
    @post = current_user.posts.build(post_params)
    if @post.save
      redirect_to post_path(@post), notice: "Post was successfully created.", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @post.update(post_params)
      redirect_to post_path(@post), notice: "Post was successfully updated.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @post.destroy!
    redirect_to posts_path, notice: "Post was successfully deleted.", status: :see_other
  end

  private

  def set_post
    @post = Post.find_by!(slug: params[:slug])
    authorize_post!
  end

  def authorize_post!
    resume_session
    return if current_user && (current_user.admin? || @post.user_id == current_user.id)

    raise ActiveRecord::RecordNotFound
  end

  def load_categories
    @categories = Category.order(:name)
  end

  def post_params
    params.require(:post).permit(:title, :content, :excerpt, :status, :featured_image, :category_id)
  end
end