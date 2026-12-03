# RubyBlog

RubyBlog is a responsive blog application built with Ruby on Rails 8.1, Ruby 3.4, and MySQL 8. It supports public articles, category browsing, featured images, authenticated authors, moderated comments, and a protected admin area.

## Tech stack

- **Backend:** Ruby 3.4.13, Ruby on Rails 8.1
- **Database:** MySQL 8 (mysql2 adapter)
- **Frontend:** Rails ERB, HTML, custom CSS, and JavaScript with Rails import maps
- **Authentication:** Rails built-in authentication with secure password hashing and role-based authorization
- **File uploads:** Active Storage with local disk storage in development
- **Environment:** Ubuntu 24.04 on WSL2

## Requirements

- Ubuntu 24.04 under WSL2
- Ruby 3.4.13 (see `.ruby-version`)
- Bundler
- MySQL 8 running in WSL, with the `rails_user` account and permission to create/use the application databases

The app uses Rails ERB views, custom responsive CSS, Rails built-in authentication, and Active Storage. It does not require Docker or a separate Rails project.

## Run locally

Run the following commands in an Ubuntu WSL terminal from the project directory. Make sure MySQL 8 is running first. Replace the password placeholder with the password for the configured MySQL `rails_user` account:

```sh
cd /home/anjali_dev/projects/rubyblog
bundle install
export RAILS_DB_PASSWORD='your-local-mysql-password'
bin/rails db:prepare
bin/dev
```

Then open [http://localhost:3000](http://localhost:3000). The server runs in the foreground; press `Ctrl+C` to stop it. Run these commands in WSL, not PowerShell.

For future sessions, set the password again in each new terminal, then start the app:

```sh
cd /home/anjali_dev/projects/rubyblog
export RAILS_DB_PASSWORD='your-local-mysql-password'
bin/dev
```

The password is read from the environment and should not be committed to the repository. `config/database.yml` connects through `/var/run/mysqld/mysqld.sock`; development and test databases are `rubyblog_development` and `rubyblog_test`. If database preparation fails, check that MySQL is running and `rails_user` can access those databases.

The development Active Storage service stores uploads under storage/; tests use 	mp/storage/.

## Running tests

Set `RAILS_DB_PASSWORD` in the WSL terminal, then run the full test suite:

```sh
bin/rails test
```

The suite covers models, public pages, posts, categories, comment submission and moderation, authentication, ownership, and admin access.

## Main pages and workflows

- `/` - homepage
- `/posts` - published article listing
- `/categories` - category directory
- `/about` and `/contact` - public information pages
- `/signup` - create a reader account
- `/session/new` - sign in
- `/admin/dashboard` - administrator dashboard
- `/admin/categories` - category management (administrators only)
- `/admin/comments` - comment moderation (administrators only)

Posts use slug URLs. Visitors can read published posts and approved comments. Signed-in users can create and manage their own posts and submit comments, which remain pending until an administrator approves them. Posts may be uncategorized. Administrators can manage categories and approve, reject, or delete comments.

The Contact page is a UI preview. It does not send or store messages.

## Accounts and administrator access

New accounts receive the `user` role; registration does not allow role selection. To grant administrator access, first create the account through `/signup`, then run this task from WSL:

```sh
bin/rails users:promote_admin EMAIL=account@example.com
```

The task promotes an existing account and is not exposed through the website. Existing unowned posts are assigned to a reserved, non-login legacy author during the ownership migration so post records are preserved.

## Database and production configuration

Use Rails migrations to change the schema; do not edit `db/schema.rb` by hand. The application uses MySQL in all environments. Production database credentials are read from `RUBYBLOG_DATABASE_PASSWORD`; configure the database, SSL termination, mail delivery, and any external storage service for the target deployment before launch.