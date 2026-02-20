# frozen_string_literal: true

RSpec.describe Rails::Grpc::Client::Base do
  describe "DSL methods" do
    it "allows setting proto_path" do
      client_class = Class.new(Rails::Grpc::Client::Base) do
        proto_path "test.proto"
      end
      
      expect(client_class.proto_file_path).to eq("test.proto")
    end
    
    it "allows setting service" do
      client_class = Class.new(Rails::Grpc::Client::Base) do
        service "Test::TestService"
      end
      
      expect(client_class.service_class_name).to eq("Test::TestService")
    end
    
    it "allows setting endpoint" do
      client_class = Class.new(Rails::Grpc::Client::Base) do
        endpoint "localhost:50051"
      end
      
      expect(client_class.endpoint_url).to eq("localhost:50051")
    end
  end
  
  describe "#call" do
    it "raises error if proto_path not set" do
      client_class = Class.new(Rails::Grpc::Client::Base)
      
      expect {
        client_class.stub
      }.to raise_error(Rails::Grpc::Client::Error, "Proto path not specified")
    end
    
    it "raises error if service not set" do
      client_class = Class.new(Rails::Grpc::Client::Base) do
        proto_path "test.proto"
      end
      
      expect {
        client_class.stub
      }.to raise_error(Rails::Grpc::Client::Error, "Service name not specified")
    end
    
    it "raises error if endpoint not set" do
      client_class = Class.new(Rails::Grpc::Client::Base) do
        proto_path "test.proto"
        service "Test::TestService"
      end
      
      expect {
        client_class.stub
      }.to raise_error(Rails::Grpc::Client::Error, "Endpoint not specified")
    end
  end
end
