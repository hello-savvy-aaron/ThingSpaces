# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Skip seeds in test environment - tests use fixtures instead
return if Rails.env.test?

# Create default roles
puts "Creating roles..."
user_role = Role.find_or_create_by!(name: Role::USER)
admin_role = Role.find_or_create_by!(name: Role::ADMIN)
puts "Roles created successfully!"

# Create admin user
puts "Creating admin user..."
admin_user = User.find_or_initialize_by(email_address: "aaroncasserole@gmail.com")
if admin_user.new_record?
  admin_user.password = SecureRandom.hex(32)
  admin_user.save!
  puts "Admin user created!"
else
  puts "Admin user already exists!"
end

# Assign admin role
unless admin_user.has_role?(Role::ADMIN)
  admin_user.add_role(Role::ADMIN)
  puts "Admin role assigned to #{admin_user.email_address}"
else
  puts "Admin role already assigned!"
end
