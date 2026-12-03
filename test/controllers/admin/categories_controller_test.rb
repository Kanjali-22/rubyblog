require "test_helper"

class Admin::CategoriesControllerTest < ActionDispatch::IntegrationTest
  test "category management requires an administrator" do
    get admin_categories_url
    assert_redirected_to new_session_path

    sign_in_as(users(:one))
    get admin_categories_url
    assert_response :forbidden
  end

  test "administrator can create update and delete an unused category" do
    sign_in_as(users(:admin))

    get admin_categories_url
    assert_response :success
    get new_admin_category_url
    assert_response :success

    assert_difference("Category.count", 1) do
      post admin_categories_url, params: { category: { name: "Reader Notes", description: "Ideas for readers.", slug: "forged-slug" } }
    end
    category = Category.find_by!(name: "Reader Notes")
    assert_equal "reader-notes", category.slug
    assert_redirected_to admin_categories_url
    follow_redirect!
    assert_select ".flash-notice", /Category was created/

    patch admin_category_url(category), params: { category: { name: "Reading Notes", description: "Updated description." } }
    assert_equal "reading-notes", category.reload.slug
    assert_redirected_to admin_categories_url

    assert_difference("Category.count", -1) { delete admin_category_url(category) }
    assert_redirected_to admin_categories_url
  end

  test "category assigned to posts cannot be deleted and shows an error" do
    sign_in_as(users(:admin))

    assert_no_difference("Category.count") do
      delete admin_category_url(categories(:culture))
    end

    assert_redirected_to edit_admin_category_url(categories(:culture))
    follow_redirect!
    assert_select ".flash-alert", /assigned to posts/
  end

  test "invalid category shows validation errors" do
    sign_in_as(users(:admin))
    post admin_categories_url, params: { category: { name: " " } }

    assert_response :unprocessable_entity
    assert_select ".validation-summary"
  end
end