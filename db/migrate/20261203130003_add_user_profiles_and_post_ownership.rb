class AddUserProfilesAndPostOwnership < ActiveRecord::Migration[8.1]
  def up
    add_column :users, :name, :string
    add_column :users, :role, :string, null: false, default: "user"
    add_index :users, :role
    add_reference :posts, :user, foreign_key: true

    if select_value("SELECT COUNT(*) FROM posts").to_i.positive?
      email = "legacy-author-#{SecureRandom.hex(8)}@rubyblog.invalid"
      digest = BCrypt::Password.create(SecureRandom.hex(64)).to_s
      now = connection.quote(Time.current)
      execute <<~SQL.squish
        INSERT INTO users (name, email_address, password_digest, role, created_at, updated_at)
        VALUES (#{quote("Imported author")}, #{quote(email)}, #{quote(digest)}, 'user', #{now}, #{now})
      SQL
      legacy_user_id = select_value("SELECT id FROM users WHERE email_address = #{quote(email)}")
      execute "UPDATE posts SET user_id = #{quote(legacy_user_id)} WHERE user_id IS NULL"
    end

    change_column_null :users, :name, false
    change_column_null :posts, :user_id, false
  end

  def down
    change_column_null :posts, :user_id, true
    remove_reference :posts, :user, foreign_key: true
    remove_index :users, :role
    remove_column :users, :role
    remove_column :users, :name
  end
end