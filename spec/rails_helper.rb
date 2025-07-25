# spec/rails_helper.rb (adicione ou verifique estas linhas)
# ...
require 'capybara/rails'
require 'capybara/rspec'
require 'selenium/webdriver'
require 'webdrivers' # Para gerenciar automaticamente os drivers de navegador

# Configura o Capybara para usar Chrome em modo headless (sem interface gráfica)
Capybara.register_driver :headless_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new(args: %w[headless disable-gpu no-sandbox window-size=1280,768])
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

RSpec.configure do |config|
  # ... outras configurações existentes ...

  # Define o driver padrão para testes de sistema que não requerem JavaScript
  config.before(:each, type: :system) do
    driven_by :rack_test
  end

  # Define o driver para testes de sistema que requerem JavaScript
  config.before(:each, type: :system, js: true) do
    driven_by :headless_chrome
  end

  # Garante que o banco de dados seja limpo para testes de sistema
  config.use_transactional_fixtures = false # Desabilita transactional fixtures para system specs
  config.before(:suite) do
    DatabaseCleaner.clean_with(:truncation) # Limpa o banco antes de todos os testes
  end
  config.before(:each) do
    DatabaseCleaner.strategy = :transaction # Usa transações para specs normais
  end
  config.before(:each, type: :system) do
    DatabaseCleaner.strategy = :truncation # Usa truncamento para system specs
  end
  config.before(:each) do
    DatabaseCleaner.start
  end
  config.after(:each) do
    DatabaseCleaner.clean
  end
end