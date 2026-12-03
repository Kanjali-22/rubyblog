require "test_helper"

class CommentsRoutingTest < ActionDispatch::IntegrationTest
  test "comments can only be created beneath a post slug" do
    assert_routing({ method: "post", path: "/posts/public-article/comments" },
                   { controller: "comments", action: "create", post_slug: "public-article" })
  end

  test "admin moderation routes resolve to protected actions" do
    assert_routing({ method: "get", path: "/admin/comments" },
                   { controller: "admin/comments", action: "index" })
    assert_routing({ method: "patch", path: "/admin/comments/1/approve" },
                   { controller: "admin/comments", action: "approve", id: "1" })
    assert_routing({ method: "patch", path: "/admin/comments/1/reject" },
                   { controller: "admin/comments", action: "reject", id: "1" })
    assert_routing({ method: "delete", path: "/admin/comments/1" },
                   { controller: "admin/comments", action: "destroy", id: "1" })
  end
end