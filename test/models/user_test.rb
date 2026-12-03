require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal "downcased@example.com", user.email_address
  end

  test "passwords are stored as digests" do
    user = users(:one)
    assert_not_equal "correct-horse-battery", user.password_digest
    assert user.authenticate("correct-horse-battery")
  end

  test "normal users are not administrators" do
    assert_not users(:one).admin?
    assert users(:admin).admin?
  end
end