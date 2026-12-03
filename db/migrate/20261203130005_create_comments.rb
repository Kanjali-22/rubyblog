class CreateComments < ActiveRecord::Migration[8.1]
  def change
    create_table :comments do |t|
      t.references :post, null: false, index: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :content, null: false
      t.string :status, null: false, default: "pending"
      t.timestamps
    end

    add_index :comments, :status
    add_index :comments, [:post_id, :status, :created_at], name: :index_comments_on_post_status_created
  end
end