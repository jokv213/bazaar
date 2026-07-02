require "database_cleaner/active_record"

RSpec.configure do |config|
  # Non-JS examples use fast transactional rollback (use_transactional_fixtures).
  # System/JS examples drive a real server in another thread, so truncate instead.
  config.before(:each, type: :system, js: true) do
    self.use_transactional_tests = false
    DatabaseCleaner.strategy = :truncation
    DatabaseCleaner.start
  end

  config.after(:each, type: :system, js: true) do
    DatabaseCleaner.clean
  end
end
