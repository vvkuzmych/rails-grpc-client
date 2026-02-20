# frozen_string_literal: true

require_relative "lib/rails/grpc/client/version"

Gem::Specification.new do |spec|
  spec.name = "rails-grpc-client"
  spec.version = Rails::Grpc::Client::VERSION
  spec.authors = ["Volodymyr Kuzmych"]
  spec.email = ["44097750+vvkuzmych@users.noreply.github.com"]

  spec.summary = "Rails DSL for integrating with Go gRPC services"
  spec.description = "Simple and powerful way to integrate Rails applications with Go microservices via gRPC. Provides clean Ruby DSL, automatic proto compilation, and connection management."
  spec.homepage = "https://github.com/vvkuzmych/rails-grpc-client"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/vvkuzmych/rails-grpc-client"
  spec.metadata["changelog_uri"] = "https://github.com/vvkuzmych/rails-grpc-client/blob/main/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore .rspec spec/])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Runtime dependencies
  spec.add_dependency "grpc", "~> 1.60"
  spec.add_dependency "grpc-tools", "~> 1.60"
  spec.add_dependency "activesupport", ">= 6.0"
  
  # Development dependencies
  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "rake", "~> 13.0"
end
