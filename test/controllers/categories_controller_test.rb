require "test_helper"

class CategoriesControllerTest < ActionDispatch::IntegrationTest
  test "index lists categories for visitors" do
    get categories_url

    assert_response :success
    assert_select "a[href='/categories/culture']", text: "Culture"
  end

  test "category page lists published posts and excludes drafts" do
    get category_url(categories(:culture))

    assert_response :success
    assert_select ".post-card h3 a", text: "Public article"
    assert_select ".post-card h3 a", { text: "Private draft", count: 0 }
  end

  test "category with no published posts has an empty state" do
    get category_url(categories(:writing))

    assert_response :success
    assert_select ".listing-empty", /No published stories in this topic yet/
  end

  test "unknown category slug returns not found" do
    get category_url(slug: "not-a-category")

    assert_response :not_found
  end
end