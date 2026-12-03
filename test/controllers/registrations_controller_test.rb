require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "new renders account form" do
    get signup_url
    assert_response :success
    assert_select "form"
    assert_select "input[name='user[name]']"
    assert_select "input[name='user[password_confirmation]']"
  end

  test "registration hashes password and ignores a requested admin role" do
    assert_difference("User.count", 1) do
      post signup_url, params: { user: { name: "New Reader", email_address: " New@Example.com ", password: "long-secure-password", password_confirmation: "long-secure-password", role: "admin" } }
    end
    created = User.find_by!(email_address: "new@example.com")
    assert_equal "user", created.role
    assert_not_equal "long-secure-password", created.password_digest
    assert created.authenticate("long-secure-password")
    assert cookies[:session_id]
    assert_redirected_to root_path
  end

  test "invalid registration displays validation errors" do
    assert_no_difference("User.count") do
      post signup_url, params: { user: { name: "", email_address: "bad", password: "short", password_confirmation: "short" } }
    end
    assert_response :unprocessable_entity
    assert_select ".validation-summary"
  end
end