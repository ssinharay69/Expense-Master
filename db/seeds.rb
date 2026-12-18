# rubocop:disable all

require 'faker'

# Apartment re-runs db:seed once inside every tenant schema (apartment:seed).
# This file builds all organisations itself from `public`, so skip those extra runs.
return unless Apartment::Tenant.current == 'public'

# Clear existing data
ActiveStorage::Attachment.destroy_all
Budget.destroy_all
Category.destroy_all
Expense.destroy_all
Notification.destroy_all
Organization.destroy_all
Subcategory.destroy_all
User.destroy_all
Wallet.destroy_all

# # Create organizations
# 5.times do
#   organization = Organization.create!(
#     name: Faker::Company.name
#   )
#   # Create admin users
#   2.times do
#     User.create!(
#       first_name: Faker::Name.first_name,
#       last_name: Faker::Name.last_name,
#       email: Faker::Internet.unique.email,
#       password: PASSWORD,
#       password_confirmation: PASSWORD,
#       organization:,
#       is_admin?: true
#     )
#   end

#   # Create regular users
#   3.times do
#     User.create!(
#       first_name: Faker::Name.first_name,
#       last_name: Faker::Name.last_name,
#       email: Faker::Internet.unique.email,
#       password: PASSWORD,
#       password_confirmation: PASSWORD,
#       organization:
#     )
#   end

#   # Create categories
#   3.times do
#     category = organization.categories.create!(
#       name: Faker::Commerce.department
#     )

#     # Create sub-categories
#     4.times do
#       category.subcategories.create!(
#         name: Faker::Commerce.product_name
#       )
#     end
#   end

#   User.where(organization:).each do |user|

#     unique_months = []
#     while unique_months.size <= 5
#       month = Faker::Number.between(from: 1, to: 12)
      
#       unless unique_months.include?(month)
#         unique_months << month
#       end
#     end

#     unique_months.each do | month | 
#       # Create wallets
#       Wallet.create!(
#         user:,
#         amount: Faker::Number.between(from: 100, to: 1000),
#         month:,
#         year: Date.current.year
#       )
#     end

#     Category.all.sample(5).each do |category|
#       # Create budgets
#       subcategory = category.subcategories.sample
#       Budget.create!(
#         user:,
#         category:,
#         subcategory:,
#         amount: Faker::Number.between(from: 100, to: 1000),
#         month: user.wallets.sample(1).first.month,
#         notes: Faker::Lorem.sentence,
#         year: Date.current.year
#       )

#       # Create expenses
#       subcategory = category.subcategories.sample
#       Expense.create!(
#         user:,
#         category:,
#         subcategory:,
#         date: Faker::Date.between(from: 6.months.ago, to: Date.current),
#         amount: Faker::Number.between(from: 10, to: 100),
#         notes: Faker::Lorem.sentence,
#         month: Faker::Number.between(from: 1, to: 12),
#         year: Date.current.year
#       )
#     end
#   end
# end

# Fixed logins, so you can sign in after every reseed without reading the output.
# Everything else is random (Faker).
DEMO_ORGANIZATION = { name: 'Demo Company', subdomain: 'demo', email: 'org@demo.com' }.freeze
DEMO_ADMIN = { first_name: 'Demo', last_name: 'Admin', email: 'admin@demo.com' }.freeze
DEMO_STAFF = { first_name: 'Demo', last_name: 'Staff', email: 'staff@demo.com' }.freeze

5.times do |index|
  demo = index.zero?
  organization = FactoryBot.create(:organization, **(demo ? DEMO_ORGANIZATION : {}))

  # Create admin users (the demo org's first admin gets the fixed login)
  2.times do |i|
    FactoryBot.create(:user, organization: organization, is_admin?: true, **(demo && i.zero? ? DEMO_ADMIN : {}))
  end

  # Create regular users (the demo org's first staff member gets the fixed login)
  3.times do |i|
    FactoryBot.create(:user, organization: organization, **(demo && i.zero? ? DEMO_STAFF : {}))
  end

  # Everything below belongs to this organisation, so it goes into its own schema.
  # Users stay in public (excluded model) even when created inside the switch.
  Apartment::Tenant.switch(organization.subdomain) do
    # Create categories
    3.times do
      category = FactoryBot.create(:category)

      # Create sub-categories
      4.times do
        FactoryBot.create(:subcategory, category: category)
      end
    end

    User.where(organization: organization).each do |user|
      unique_months = (1..12).to_a.sample(5)
      unique_months.each do |month|
        FactoryBot.create(:wallet, user: user, month: month)
      end

      Category.all.sample(5).each do |category|
        subcategory = category.subcategories.sample
        month = user.wallets.sample(1).first.month
        FactoryBot.create(:budget, user: user, category: category, subcategory: subcategory, month: month)
        FactoryBot.create(:expense, user: user, category: category, subcategory: subcategory, month: month)
      end
    end
  end
end


puts 'Fixed logins (organization: Demo Company)'
puts "  Admin: #{DEMO_ADMIN[:email]}"
puts "  Staff: #{DEMO_STAFF[:email]}"
puts "Password for all the users is: #{PASSWORD}"
