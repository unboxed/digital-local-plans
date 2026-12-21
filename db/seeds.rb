# frozen_string_literal: true

# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

if Rails.env.development?
  unboxed = Organisation.find_or_create_by!(name: "Unboxed") do |organisation|
    organisation.email = "dlp@unboxed.co"
  end

  User.find_or_create_by!(email: "dev@unboxedconsulting.com") do |user|
    user.password = "developer"
    user.organisation = unboxed
    user.admin = true
  end
end
