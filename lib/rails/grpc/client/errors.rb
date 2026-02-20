# frozen_string_literal: true

module Rails
  module Grpc
    module Client
      class Error < StandardError; end
      class GrpcError < Error; end
      class NotFoundError < GrpcError; end
      class InvalidArgumentError < GrpcError; end
      class UnauthenticatedError < GrpcError; end
      class ConnectionError < GrpcError; end
    end
  end
end
