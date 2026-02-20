# Quick Start Guide 🚀

Get `rails-grpc-client` working in 10 minutes.

## Prerequisites

1. Go installed (for running example service)
2. Ruby >= 3.0
3. Rails >= 6.0

## Step 1: Install Gem

```bash
cd /Users/vkuzm/RubymineProjects/rails-grpc-client
bundle install
```

## Step 2: Run Example Go Service

```bash
cd examples/go_service

# Install dependencies
go mod init user-service
go get google.golang.org/grpc
go get google.golang.org/protobuf

# Generate proto
protoc --go_out=. --go_opt=paths=source_relative \
       --go-grpc_out=. --go-grpc_opt=paths=source_relative \
       ../user_service.proto

# Run service
go run main.go

# Output: 🚀 Go gRPC User Service listening on :50051
```

## Step 3: Test from Rails

```ruby
# In Rails console
require 'rails/grpc/client'

# First, compile proto
Rails::Grpc::Client::Generator.compile_proto(
  'examples/user_service.proto',
  output_dir: 'lib/grpc'
)

# Create client
class UserServiceClient < Rails::Grpc::Client::Base
  proto_path "examples/user_service.proto"
  service "User::UserService"
  endpoint "localhost:50051"
  
  def get_user(id)
    call(:GetUser, user_id: id)
  end
end

# Use it
client = UserServiceClient.new
user = client.get_user(1)

puts user.name   # => "John Doe"
puts user.email  # => "john@example.com"
```

## Step 4: Use in Rails Controller

```ruby
# app/grpc_clients/user_service_client.rb
class UserServiceClient < Rails::Grpc::Client::Base
  proto_path "protos/user_service.proto"
  service "User::UserService"
  endpoint "localhost:50051"
  
  def get_user(id)
    call(:GetUser, user_id: id)
  end
end

# app/controllers/api/users_controller.rb
class Api::UsersController < ApplicationController
  def show
    user = UserServiceClient.new.get_user(params[:id])
    render json: user.to_h
  rescue Rails::Grpc::Client::NotFoundError
    render json: { error: 'Not found' }, status: 404
  end
end
```

## Common Commands

```bash
# Install dependencies
bundle install

# Run tests
bundle exec rspec

# Build gem
gem build rails-grpc-client.gemspec

# Install locally
gem install rails-grpc-client-0.1.0.gem

# Use in Rails
# Gemfile
gem 'rails-grpc-client', path: '/Users/vkuzm/RubymineProjects/rails-grpc-client'
```

## Architecture

```
┌─────────────────┐       gRPC        ┌──────────────────┐
│                 │  ──────────────>   │                  │
│   Rails App     │   localhost:50051  │   Go Service     │
│  (Ruby/Rails)   │  <──────────────   │   (Golang)       │
│                 │                    │                  │
└─────────────────┘                    └──────────────────┘
        │                                       │
        │                                       │
   PostgreSQL                               MongoDB
```

## What's Next?

1. Add more methods to your client
2. Handle errors properly
3. Add connection pooling
4. Deploy Go service to production
5. Configure endpoints via ENV

Happy coding! 🎉
