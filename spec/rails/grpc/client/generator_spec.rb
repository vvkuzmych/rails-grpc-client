# frozen_string_literal: true

RSpec.describe Rails::Grpc::Client::Generator do
  describe ".compile_proto" do
    it "creates output directory if it doesn't exist" do
      output_dir = 'tmp/test_grpc'
      FileUtils.rm_rf(output_dir)
      
      expect(Dir.exist?(output_dir)).to be false
      
      allow(Rails::Grpc::Client::Generator).to receive(:system).and_return(true)
      
      Rails::Grpc::Client::Generator.compile_proto(
        'examples/user_service.proto',
        output_dir: output_dir
      )
      
      expect(Dir.exist?(output_dir)).to be true
      
      FileUtils.rm_rf(output_dir)
    end
    
    it "raises error if proto compilation fails" do
      allow(Rails::Grpc::Client::Generator).to receive(:system).and_return(false)
      
      expect {
        Rails::Grpc::Client::Generator.compile_proto('nonexistent.proto')
      }.to raise_error(Rails::Grpc::Client::Error, /Failed to compile proto file/)
    end
  end
end
