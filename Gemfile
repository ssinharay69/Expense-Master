# frozen_string_literal: true

source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '3.4.13'
gem 'bcrypt', '~> 3.1.7'
gem 'bootsnap', '>= 1.4.4', require: false
gem 'bullet', '~> 7.0'
gem 'bulma-rails', '~> 0.9.4'
gem 'chartkick', '~> 5.0', '>= 5.0.2'
# json 3 removed the quirks_mode option that Rails 7.1 still passes. Lift on Rails 8.
gem 'json', '< 3'
gem 'jbuilder', '~> 2.7'
gem 'pg', '~> 1.1'
gem 'prawn', '~> 2.4'
gem 'prawn-table', '~> 0.2.2'
gem 'puma', '~> 6.4'
gem 'rails', '~> 7.2.3'
gem 'ros-apartment', require: 'apartment'
gem 'rubocop', require: false
gem 'sass-rails', '>= 6'
gem 'turbolinks', '~> 5'
gem 'webpacker', '~> 5.0'
gem 'whenever', require: false

group :development, :test do
  gem 'byebug', platforms: %i[mri mingw x64_mingw]
  gem 'factory_bot_rails'
  gem 'faker'
end

group :development do
  gem 'better_errors', '~> 2.10', '>= 2.10.1'
  gem 'guard', '~> 2.18'
  gem 'guard-livereload', '~> 2.5', '>= 2.5.2'
  gem 'letter_opener_web'
  gem 'listen', '~> 3.3'
  gem 'pry', '~> 0.14.2'
  gem 'rack-livereload', '~> 0.5.1'
  gem 'spring'
  gem 'web-console', '>= 4.1.0'
end

group :test do
  gem 'capybara', '>= 3.26'
  gem 'rails-controller-testing'
  gem 'rspec-rails'
  gem 'selenium-webdriver', '>= 4.0.0.rc1'
  gem 'simplecov', require: false
  gem 'webdrivers'
end

gem 'tailwindcss-rails', '~> 2.0'
gem 'tzinfo-data', platforms: %i[mingw mswin x64_mingw jruby]
