namespace :users do
  desc "Promote an existing account to administrator (requires EMAIL=account@example.com)"
  task promote_admin: :environment do
    email = ENV.fetch("EMAIL") { abort "Set EMAIL to the existing account to promote." }
    user = User.find_by(email_address: email.strip.downcase)
    abort "No account found for the supplied email." unless user

    user.update!(role: "admin")
    puts "Administrator role granted to account id #{user.id}."
  end
end