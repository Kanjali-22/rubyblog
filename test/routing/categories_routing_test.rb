require "test_helper"

class CategoriesRoutingTest < ActionDispatch::IntegrationTest
  test "public category routes use slugs" do
    assert_routing({ method: "get", path: "/categories/culture" },
                   { controller: "categories", action: "show", slug: "culture" })
  end

  test "admin category routes resolve to protected management actions" do
    assert_routing({ method: "get", path: "/admin/categories" },
                   { controller: "admin/categories", action: "index" })
    assert_routing({ method: "patch", path: "/admin/categories/culture" },
                   { controller: "admin/categories", action: "update", slug: "culture" })
  end
end