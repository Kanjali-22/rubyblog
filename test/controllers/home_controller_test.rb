require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "homepage shows editorial hero and featured published posts only" do
    get root_url
    assert_response :success
    assert_select "h1", /Ideas worth/
    assert_select ".post-card h3", text: "Public article"
    assert_select ".post-card h3", { text: "Private draft", count: 0 }
    assert_select ".topic-chip", minimum: 1
  end

  test "homepage renders an empty state without published posts" do
    Post.delete_all
    get root_url
    assert_response :success
    assert_select ".empty-state", /first story is still taking shape/
  end

  test "about page is available" do
    get about_url
    assert_response :success
    assert_select "h1", /Good writing makes/
  end

  test "contact page clearly says the form is not connected" do
    get contact_url
    assert_response :success
    assert_select "form.contact-form"
    assert_select "input[type=email][required]"
    assert_select "button[disabled]", /coming soon/
    assert_select ".form-note", /not connected/
  end
end