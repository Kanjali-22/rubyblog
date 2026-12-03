require "test_helper"

class Admin::DashboardControllerTest < ActionDispatch::IntegrationTest
  test "requires authentication" do
    get admin_dashboard_url
    assert_redirected_to new_session_path
  end

  test "denies normal users" do
    sign_in_as(users(:one))
    get admin_dashboard_url
    assert_response :forbidden
  end

  test "allows administrators and renders each management link once" do
    sign_in_as(users(:admin))
    get admin_dashboard_url
    assert_response :success
    assert_select "h1", "Admin access"
    assert_select ".admin-dashboard-links a", { text: "Manage categories", count: 1 }
    assert_select ".admin-dashboard-links a", { text: "Moderate comments", count: 1 }
  end
end