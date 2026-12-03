require "test_helper"

class CategoryTest < ActiveSupport::TestCase
  test "normalizes category name and generates slug" do
    category = Category.create!(name: "  Books & Ideas  ", description: "Reading and thought.")

    assert_equal "Books & Ideas", category.name
    assert_equal "books-ideas", category.slug
  end

  test "generates distinct slugs for different names with the same parameterized form" do
    first = Category.create!(name: "Art & Design")
    second = Category.create!(name: "Art Design")

    assert_equal "art-design", first.slug
    assert_equal "art-design-2", second.slug
  end

  test "requires a unique name and valid slug" do
    duplicate_name = Category.new(name: "culture")
    assert_not duplicate_name.valid?
    assert_includes duplicate_name.errors[:name], "has already been taken"

    category = categories(:writing)
    category.slug = "not a valid slug"
    assert_not category.valid?
    assert_includes category.errors[:slug], "is invalid"
  end

  test "cannot be deleted while posts are assigned" do
    category = categories(:culture)

    assert_not category.destroy
    assert category.errors[:base].any?
    assert Category.exists?(category.id)
  end
end