# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

Usuario.find_or_create_by!(email: "usuario1@example.com") do |u|
  u.password = "senha123"
  u.password_confirmation = "senha123"
  u.role = 0
end

Usuario.find_or_create_by!(email: "admin@example.com") do |u|
  u.password = "admin123"
  u.password_confirmation = "admin123"
  u.role = 1
end


