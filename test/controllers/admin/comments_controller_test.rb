require "test_helper"

class Admin::CommentsControllerTest < ActionDispatch::IntegrationTest
  test "moderation requires authentication and admin role" do
    get admin_comments_url
    assert_redirected_to new_session_path

    comment = Comment.create!(post: posts(:published_post), user: users(:one), content: "Moderation target")
    sign_in_as(users(:one))
    get admin_comments_url
    assert_response :forbidden
    patch approve_admin_comment_url(comment)
    assert_response :forbidden
    assert_equal "pending", comment.reload.status
    delete admin_comment_url(comment)
    assert_response :forbidden
    assert Comment.exists?(comment.id)
  end

  test "admin can filter queues and review author and post" do
    approved = Comment.create!(post: posts(:published_post), user: users(:one), content: "Approved content", status: "approved")
    Comment.create!(post: posts(:published_post), user: users(:two), content: "Pending content", status: "pending")
    Comment.create!(post: posts(:published_post), user: users(:two), content: "Rejected content", status: "rejected")
    sign_in_as(users(:admin))

    get admin_comments_url(status: "approved")
    assert_response :success
    assert_select ".moderation-card", /Approved content/
    assert_select ".moderation-card", /Author One/
    assert_select ".moderation-card", /Public article/
    assert_select ".moderation-card", { text: /Pending content/, count: 0 }
    assert_equal "approved", approved.reload.status
  end

  test "admin can approve reject and delete comments" do
    sign_in_as(users(:admin))
    pending = Comment.create!(post: posts(:published_post), user: users(:one), content: "Approve this")
    rejected = Comment.create!(post: posts(:published_post), user: users(:two), content: "Reject this")

    patch approve_admin_comment_url(pending, status: "pending")
    assert_equal "approved", pending.reload.status
    assert_redirected_to admin_comments_url(status: "pending")
    follow_redirect!
    assert_select ".flash-notice", /Comment approved/

    patch reject_admin_comment_url(rejected, status: "pending")
    assert_equal "rejected", rejected.reload.status
    assert_redirected_to admin_comments_url(status: "pending")

    assert_difference("Comment.count", -1) { delete admin_comment_url(rejected, status: "rejected") }
    assert_redirected_to admin_comments_url(status: "rejected")
  end
end