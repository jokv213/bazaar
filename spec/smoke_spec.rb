require "rails_helper"

RSpec.describe "application boot" do
  it "loads the test environment" do
    expect(Rails.env).to eq("test")
  end

  it "has the full gem stack available" do
    expect(defined?(Devise)).to be_truthy
    expect(defined?(Pundit)).to be_truthy
    expect(defined?(Sidekiq)).to be_truthy
    expect(defined?(AASM)).to be_truthy
    expect(defined?(Money)).to be_truthy
  end
end
