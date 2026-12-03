require "test_helper"

class CommentsControllerTest < ActionDispatch::IntegrationTest
  test "visitors see approved comments only and cannot submit" do
    approved = Comment.create!(post: posts(:published_post), user: users(:one), content: "A visible approved comment", status: "approved")
    Comment.create!(post: posts(:published_post), user: users(:two), content: "A hidden pending comment", status: "pending")

    get post_url(posts(:published_post))
    assert_response :success
    assert_select ".comment-card", /A visible approved comment/
    assert_select ".comment-card", { text: /A hidden pending comment/, count: 0 }
    assert_select ".comment-form", count: 0
    assert_select ".comment-sign-in", /sign in/
    assert_equal users(:one).name, approved.user.name
  end

  test "guest comment submission requires authentication" do
    assert_no_difference("Comment.count") do
      post post_comments_url(posts(:published_post)), params: { comment: { content: "A guest comment" } }
    end
    assert_redirected_to new_session_path
  end

  test "signed-in comment is always pending and uses current user and post" do
    sign_in_as(users(:two))
    assert_difference("Comment.count", 1) do
      post post_comments_url(posts(:published_post)), params: { comment: { content: "Please approve this", status: "approved", user_id: users(:one).id } }
    end
    comment = Comment.order(:id).last
    assert_equal "pending", comment.status
    assert_equal users(:two), comment.user
    assert_equal posts(:published_post), comment.post
    assert_redirected_to post_url(posts(:published_post), anchor: "comments")

    get post_url(posts(:published_post))
    assert_select ".comment-card", { text: /Please approve this/, count: 0 }
  end

  test "invalid comment displays validation errors on the post page" do
    sign_in_as(users(:one))
    assert_no_difference("Comment.count") do
      post post_comments_url(posts(:published_post)), params: { comment: { content: " " } }
    end
    assert_response :unprocessable_entity
    assert_select ".comment-form .validation-summary", /Content can't be blank/
  end

  test "comments cannot be submitted to a draft post" do
    sign_in_as(users(:one))
    assert_no_difference("Comment.count") do
      post post_comments_url(posts(:draft_post)), params: { comment: { content: "Draft comment" } }
    end
    assert_response :not_found
  end

  test "published post displays an empty state when there are no approved comments" do
    get post_url(posts(:published_post))
    assert_response :success
    assert_select ".comment-empty-state", /No comments yet/
  end
end