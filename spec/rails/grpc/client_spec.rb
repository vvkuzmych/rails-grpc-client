# frozen_string_literal: true

RSpec.describe Rails::Grpc::Client do
  it "has a version number" do
    expect(Rails::Grpc::Client::VERSION).not_to be nil
  end

  it "has a default timeout" do
    expect(Rails::Grpc::Client.default_timeout).to eq(5)
  end
  
  it "allows configuring default timeout" do
    Rails::Grpc::Client.configure do |config|
      config.default_timeout = 10
    end
    
    expect(Rails::Grpc::Client.default_timeout).to eq(10)
    
    # Reset
    Rails::Grpc::Client.default_timeout = 5
  end
  
  describe "class definitions" do
    it "defines Base class" do
      expect(Rails::Grpc::Client::Base).to be_a(Class)
    end
    
    it "defines error classes" do
      expect(Rails::Grpc::Client::Error).to be < StandardError
      expect(Rails::Grpc::Client::GrpcError).to be < Rails::Grpc::Client::Error
      expect(Rails::Grpc::Client::NotFoundError).to be < Rails::Grpc::Client::GrpcError
    end
    
    it "defines Generator class" do
      expect(Rails::Grpc::Client::Generator).to be_a(Class)
    end
  end
end
