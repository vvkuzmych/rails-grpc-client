# frozen_string_literal: true

require 'fileutils'

module Rails
  module Grpc
    module Client
      class Generator
        def self.compile_proto(proto_path, output_dir: 'lib/grpc')
          FileUtils.mkdir_p(output_dir)
          
          proto_dir = File.dirname(proto_path)
          proto_file = File.basename(proto_path)
          
          # Compile proto to Ruby
          cmd = "grpc_tools_ruby_protoc " \
                "-I #{proto_dir} " \
                "--ruby_out=#{output_dir} " \
                "--grpc_out=#{output_dir} " \
                "#{proto_path}"
          
          system(cmd) or raise Error, "Failed to compile proto file: #{proto_path}"
          
          puts "✅ Proto compiled successfully to #{output_dir}"
        end
      end
    end
  end
end
