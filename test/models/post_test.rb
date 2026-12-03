require "test_helper"

class PostTest < ActiveSupport::TestCase
  test "requires a title and content" do
    post = Post.new(title: " ", content: " ")

    assert_not post.valid?
    assert_includes post.errors[:title], "can't be blank"
    assert_includes post.errors[:content], "can't be blank"
  end

  test "generates a unique slug from the title" do
    post = Post.create!(title: "A New Story", content: "Body", status: "draft", user: users(:one))
    another = Post.create!(title: "A New Story", content: "More body", status: "draft", user: users(:one))

    assert_equal "a-new-story", post.slug
    assert_equal "a-new-story-2", another.slug
    assert_equal "a-new-story", post.to_param
  end

  test "category is optional and associated when assigned" do
    assert_nil Post.new.category
    assert_equal categories(:culture), posts(:published_post).category
  end

  test "rejects a category id that does not refer to a category" do
    post = Post.new(title: "Story", content: "Body", user: users(:one), category_id: 0)

    assert_not post.valid?
    assert_includes post.errors[:category], "can't be blank"
  end
  test "has comments associated with the post" do
    comment = Comment.create!(post: posts(:published_post), user: users(:one), content: "An attached comment")

    assert_includes posts(:published_post).comments, comment
  end

  test "sets published_at when published" do
    post = Post.create!(title: "Published story", content: "Body", status: "published", user: users(:one))

    assert_not_nil post.published_at
  end

  test "rejects unsupported statuses" do
    post = Post.new(title: "Story", content: "Body", status: "archived")

    assert_not post.valid?
    assert_includes post.errors[:status], "is not included in the list"
  end
end