# frozen_string_literal: true

module Rails
  module Grpc
    module Client
      class Base
        class << self
          attr_accessor :proto_file_path, :service_class_name, :endpoint_url, :stub_instance
          
          def proto_path(path)
            self.proto_file_path = path
          end
          
          def service(name)
            self.service_class_name = name
          end
          
          def endpoint(url)
            self.endpoint_url = url
          end
          
          def stub
            @stub_instance ||= create_stub
          end
          
          private
          
          def create_stub
            raise Error, "Proto path not specified" unless proto_file_path
            raise Error, "Service name not specified" unless service_class_name
            raise Error, "Endpoint not specified" unless endpoint_url
            
            # Load compiled proto
            require_relative compiled_proto_path
            
            # Get service stub class
            service_class = Object.const_get(service_class_name)
            
            # Create stub with endpoint
            service_class::Stub.new(endpoint_url, :this_channel_is_insecure)
          end
          
          def compiled_proto_path
            # Path to compiled Ruby code from proto
            proto_name = File.basename(proto_file_path, '.proto')
            "#{Rails.root}/lib/grpc/#{proto_name}_pb"
          end
        end
        
        def initialize
          @stub = self.class.stub
        end
        
        def call(method_name, **params)
          request_class = request_class_for(method_name)
          request = request_class.new(**params)
          
          response = @stub.public_send(method_name.to_s.underscore, request)
          
          ResponseWrapper.new(response)
        rescue GRPC::BadStatus => e
          handle_grpc_error(e)
        end
        
        private
        
        def request_class_for(method_name)
          # Get request class from proto
          Object.const_get("#{method_name}Request")
        end
        
        def handle_grpc_error(error)
          case error.code
          when GRPC::Core::StatusCodes::NOT_FOUND
            raise NotFoundError, error.details
          when GRPC::Core::StatusCodes::INVALID_ARGUMENT
            raise InvalidArgumentError, error.details
          when GRPC::Core::StatusCodes::UNAUTHENTICATED
            raise UnauthenticatedError, error.details
          else
            raise GrpcError, "gRPC error (#{error.code}): #{error.details}"
          end
        end
      end
      
      class ResponseWrapper
        def initialize(grpc_response)
          @response = grpc_response
        end
        
        def method_missing(method, *args)
          if @response.respond_to?(method)
            @response.public_send(method, *args)
          else
            super
          end
        end
        
        def respond_to_missing?(method, include_private = false)
          @response.respond_to?(method) || super
        end
        
        def to_h
          @response.to_h
        end
      end
    end
  end
end
