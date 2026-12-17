# frozen_string_literal: true

# spec/factories/categories.rb
FactoryBot.define do
  factory :category do
    # Names must be unique within an organisation's schema, and every spec example
    # now shares one schema, so random Faker names could collide. The sequence is
    # written in letters only (base 26 -> a..z) because names may not contain digits.
    sequence(:name) { |n| "#{Faker::Commerce.department(max: 1)} #{n.to_s(26).tr('0-9a-p', 'a-z')}" }
  end
end
