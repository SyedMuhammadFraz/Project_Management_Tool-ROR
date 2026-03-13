# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

["Admin", "Project Manager", "Team Lead", "Team Member", "QA"].each do |r|
  Role.find_or_create_by!(name: r)
end

# ---- Create Organization ----
org = Organization.find_or_create_by!(name: "Main Organization")

# ---- Get role IDs ----
admin_role_id   = Role.find_by!(name: "Admin").id
pm_role_id      = Role.find_by!(name: "Project Manager").id
lead_role_id    = Role.find_by!(name: "Team Lead").id
member_role_id  = Role.find_by!(name: "Team Member").id
qa_role_id      = Role.find_by!(name: "QA").id

# ---- Create Admin User ----
User.find_or_create_by!(email: "admin@example.com") do |user|
  user.password = "password123"
  user.name = "Admin"
  user.role_id = admin_role_id
  user.organization_id = org.id
end

# ---- Create Sample Users ----
User.find_or_create_by!(email: "pm@example.com") do |user|
  user.password         = "password123"
  user.name             = "Project Manager"
  user.role_id          = pm_role_id
  user.organization_id  = org.id
end

User.find_or_create_by!(email: "lead@example.com") do |user|
  user.password         = "password123"
  user.name = "Team Lead"
  user.role_id          = lead_role_id
  user.organization_id  = org.id
end

User.find_or_create_by!(email: "member@example.com") do |user|
  user.password         = "password123"
  user.name = "Team Member"
  user.role_id          = member_role_id
  user.organization_id  = org.id
end

User.find_or_create_by!(email: "qa@example.com") do |user|
  user.password         = "password123"
  user.name = "QA Tester"
  user.role_id          = qa_role_id
  user.organization_id  = org.id
end

puts "✅ Seed data created successfully!"
