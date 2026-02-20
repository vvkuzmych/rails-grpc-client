# frozen_string_literal: true

require_relative "client/version"
require_relative "client/errors"
require_relative "client/generator"
require_relative "client/base"

module Rails
  module Grpc
    module Client
      class << self
        attr_accessor :default_timeout
        
        def configure
          yield self
        end
      end
      
      self.default_timeout = 5
    end
  end
end
