require "test_helper"

class PostsControllerTest < ActionDispatch::IntegrationTest
  test "index lists published posts, categories, and excludes drafts without login" do
    get posts_url
    assert_response :success
    assert_select ".post-card h3 a", text: "Public article"
    assert_select ".post-category a", text: "Culture"
    assert_select ".post-card h3 a", { text: "Private draft", count: 0 }
  end

  test "index renders an empty state when no posts are published" do
    Post.delete_all
    get posts_url
    assert_response :success
    assert_select ".listing-empty", /Nothing published just yet/
  end

  test "show displays published post by slug and category link" do
    second = Post.create!(title: "Another public story", content: "A second story", status: "published", user: users(:one))
    get post_url(posts(:published_post))
    assert_response :success
    assert_select "h1", "Public article"
    assert_select ".article-header .post-category a", text: "Culture"
    assert_select ".related-section a", text: second.title
  end

  test "attached featured image renders in cards and article" do
    post = posts(:published_post)
    post.featured_image.attach(io: StringIO.new("image bytes"), filename: "cover.png", content_type: "image/png")
    get posts_url
    assert_response :success
    assert_select ".post-card-image[alt='Public article']"
    get post_url(post)
    assert_response :success
    assert_select ".article-featured-image img[alt='Public article']"
  end

  test "draft is not publicly accessible without its owner" do
    get post_url(posts(:draft_post))
    assert_response :not_found
  end

  test "owner can view their draft" do
    sign_in_as(users(:one))
    get post_url(posts(:draft_post))
    assert_response :success
    assert_select "h1", "Private draft"
  end

  test "draft is hidden from another signed-in user" do
    sign_in_as(users(:two))
    get post_url(posts(:draft_post))
    assert_response :not_found
  end

  test "new requires sign in and renders category and image fields" do
    get new_post_url
    assert_redirected_to new_session_path
    sign_in_as(users(:one))
    get new_post_url
    assert_response :success
    assert_select "input[type=file][name='post[featured_image]']"
    assert_select "select[name='post[category_id]'] option", text: "Culture"
    assert_select ".authorization-notice"
  end

  test "create assigns category and signed-in user despite forged user_id" do
    sign_in_as(users(:one))
    assert_difference("Post.count", 1) do
      post posts_url, params: { post: { title: "Created story", content: "Created body", status: "published", category_id: categories(:culture).id, user_id: users(:two).id } }
    end
    created = Post.order(:id).last
    assert_equal users(:one).id, created.user_id
    assert_equal categories(:culture), created.category
    assert_redirected_to post_url(created)
  end

  test "create re-renders invalid post with unprocessable entity" do
    sign_in_as(users(:one))
    assert_no_difference("Post.count") do
      post posts_url, params: { post: { title: "", content: "", status: "draft" } }
    end
    assert_response :unprocessable_entity
    assert_select ".validation-summary"
  end

  test "owner can edit update and delete their post" do
    sign_in_as(users(:one))
    get edit_post_url(posts(:draft_post))
    assert_response :success
    patch post_url(posts(:draft_post)), params: { post: { title: "Revised draft", content: "Updated body", category_id: categories(:writing).id } }
    assert_redirected_to post_url(posts(:draft_post).reload)
    assert_equal "revised-draft", posts(:draft_post).reload.slug
    assert_equal categories(:writing), posts(:draft_post).reload.category
    assert_difference("Post.count", -1) { delete post_url(posts(:draft_post)) }
    assert_redirected_to posts_url
  end

  test "another user cannot edit update or delete an owner's post" do
    sign_in_as(users(:two))
    get edit_post_url(posts(:draft_post))
    assert_response :not_found
    assert_no_difference("Post.count") do
      patch post_url(posts(:draft_post)), params: { post: { title: "Stolen" } }
      assert_response :not_found
      delete post_url(posts(:draft_post))
      assert_response :not_found
    end
  end

  test "admin can manage another user's draft" do
    sign_in_as(users(:admin))
    get post_url(posts(:draft_post))
    assert_response :success
    get edit_post_url(posts(:draft_post))
    assert_response :success
  end
end