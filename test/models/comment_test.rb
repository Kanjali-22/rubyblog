require "test_helper"

class CommentTest < ActiveSupport::TestCase
  test "belongs to a post and user and defaults to pending" do
    comment = Comment.new(post: posts(:published_post), user: users(:one), content: "A thoughtful reply")

    assert_equal "pending", comment.status
    assert comment.valid?
    assert_equal posts(:published_post), comment.post
    assert_equal users(:one), comment.user
  end

  test "requires a post and user" do
    comment = Comment.new(content: "A valid comment body")

    assert_not comment.valid?
    assert_includes comment.errors[:post], "must exist"
    assert_includes comment.errors[:user], "must exist"
  end

  test "requires content and rejects unsupported statuses" do
    comment = Comment.new(post: posts(:published_post), user: users(:one), content: " ", status: "visible")

    assert_not comment.valid?
    assert_includes comment.errors[:content], "can't be blank"
    assert_includes comment.errors[:status], "is not included in the list"
  end

  test "enforces the comment length limit" do
    comment = Comment.new(post: posts(:published_post), user: users(:one), content: "x" * 5_001)

    assert_not comment.valid?
    assert_includes comment.errors[:content], "is too long (maximum is 5000 characters)"
  end

  test "approved scope excludes pending and rejected comments" do
    post = posts(:published_post)
    approved = Comment.create!(post: post, user: users(:one), content: "A helpful response", status: "approved")
    Comment.create!(post: post, user: users(:two), content: "Waiting for review", status: "pending")
    Comment.create!(post: post, user: users(:two), content: "Rejected response", status: "rejected")

    assert_equal [approved], Comment.approved.where(post: post).to_a
  end
end