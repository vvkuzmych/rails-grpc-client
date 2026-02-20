# frozen_string_literal: true

namespace :grpc do
  desc "Compile proto file to Ruby"
  task :compile, [:proto_path] => :environment do |t, args|
    proto_path = args[:proto_path] || ENV['PROTO_PATH']
    
    unless proto_path
      puts "Usage: rake grpc:compile[protos/my_service.proto]"
      puts "   or: PROTO_PATH=protos/my_service.proto rake grpc:compile"
      exit 1
    end
    
    unless File.exist?(proto_path)
      puts "❌ Proto file not found: #{proto_path}"
      exit 1
    end
    
    output_dir = ENV['OUTPUT_DIR'] || 'lib/grpc'
    
    Rails::Grpc::Client::Generator.compile_proto(proto_path, output_dir: output_dir)
    
    puts "✅ Proto compiled successfully!"
    puts "   Output: #{output_dir}"
  end
  
  desc "Compile all proto files in protos/ directory"
  task :compile_all => :environment do
    proto_dir = 'protos'
    
    unless Dir.exist?(proto_dir)
      puts "❌ Directory not found: #{proto_dir}"
      exit 1
    end
    
    proto_files = Dir.glob("#{proto_dir}/**/*.proto")
    
    if proto_files.empty?
      puts "⚠️  No proto files found in #{proto_dir}"
      exit 0
    end
    
    puts "Found #{proto_files.size} proto file(s):"
    proto_files.each { |f| puts "  - #{f}" }
    puts
    
    proto_files.each do |proto_path|
      Rails::Grpc::Client::Generator.compile_proto(proto_path, output_dir: 'lib/grpc')
    end
    
    puts "✅ All proto files compiled successfully!"
  end
  
  desc "Test connection to gRPC service"
  task :test_connection, [:endpoint] => :environment do |t, args|
    endpoint = args[:endpoint] || ENV['GRPC_ENDPOINT'] || 'localhost:50051'
    
    puts "Testing connection to #{endpoint}..."
    
    begin
      require 'grpc'
      
      # Try to create a channel
      channel = GRPC::Core::Channel.new(endpoint, {}, :this_channel_is_insecure)
      
      # Check connectivity
      state = channel.connectivity_state(true)
      
      case state
      when GRPC::Core::ConnectivityStates::READY
        puts "✅ Connected successfully to #{endpoint}"
      when GRPC::Core::ConnectivityStates::IDLE
        puts "⚠️  Connection idle. Service may be available."
      else
        puts "❌ Connection failed. State: #{state}"
      end
      
      channel.close
    rescue => e
      puts "❌ Error: #{e.message}"
    end
  end
end
