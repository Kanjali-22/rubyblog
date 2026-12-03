class AddPublishingFieldsToPosts < ActiveRecord::Migration[8.1]
  def up
    add_column :posts, :excerpt, :text
    add_column :posts, :slug, :string
    add_column :posts, :status, :string, null: false, default: "draft"
    add_column :posts, :published_at, :datetime

    Post.reset_column_information
    Post.unscoped.find_each do |post|
      base = post.title.to_s.parameterize.presence || "post"
      candidate = "#{base}-#{post.id}"
      post.update_columns(slug: candidate)
    end

    change_column_null :posts, :slug, false
    add_index :posts, :slug, unique: true
    add_index :posts, :status
    add_index :posts, :published_at
  end

  def down
    remove_index :posts, :published_at
    remove_index :posts, :status
    remove_index :posts, :slug
    remove_column :posts, :published_at
    remove_column :posts, :status
    remove_column :posts, :slug
    remove_column :posts, :excerpt
  end
end