# Rails::Grpc::Client 🔗

Simple and powerful DSL for integrating Rails applications with Go gRPC microservices.

## Why This Gem?

Rails (Ruby) + Go microservices architecture is common, but integrating them via gRPC requires boilerplate code. This gem provides a clean Rails-style DSL.

## Installation

```ruby
gem 'rails-grpc-client'
```

```bash
bundle install
```

## Quick Start

### 1. Create Go gRPC Service

```proto
// protos/user_service.proto
syntax = "proto3";

package user;

service UserService {
  rpc GetUser (GetUserRequest) returns (GetUserResponse);
  rpc ListUsers (ListUsersRequest) returns (ListUsersResponse);
}

message GetUserRequest {
  int64 user_id = 1;
}

message GetUserResponse {
  int64 id = 1;
  string name = 2;
  string email = 3;
}

message ListUsersRequest {
  int32 page = 1;
  int32 per_page = 2;
}

message ListUsersResponse {
  repeated User users = 1;
  int32 total = 2;
}

message User {
  int64 id = 1;
  string name = 2;
  string email = 3;
}
```

### 2. Compile Proto (one-time)

```ruby
# lib/tasks/grpc.rake
namespace :grpc do
  desc "Compile proto files"
  task :compile do
    Rails::Grpc::Client::Generator.compile_proto(
      'protos/user_service.proto',
      output_dir: 'lib/grpc'
    )
  end
end
```

```bash
rake grpc:compile
```

### 3. Create Rails Client

```ruby
# app/grpc_clients/user_service_client.rb
class UserServiceClient < Rails::Grpc::Client::Base
  proto_path "protos/user_service.proto"
  service "User::UserService"
  endpoint "localhost:50051"
  
  def get_user(user_id)
    call(:GetUser, user_id: user_id)
  end
  
  def list_users(page: 1, per_page: 20)
    call(:ListUsers, page: page, per_page: per_page)
  end
end
```

### 4. Use in Rails

```ruby
# app/controllers/users_controller.rb
class UsersController < ApplicationController
  def show
    client = UserServiceClient.new
    user = client.get_user(params[:id])
    
    render json: {
      id: user.id,
      name: user.name,
      email: user.email
    }
  rescue Rails::Grpc::Client::NotFoundError => e
    render json: { error: 'User not found' }, status: :not_found
  end
  
  def index
    client = UserServiceClient.new
    result = client.list_users(page: params[:page], per_page: 20)
    
    render json: {
      users: result.users.map(&:to_h),
      total: result.total
    }
  end
end
```

## Features

### ✅ Clean DSL

```ruby
class MyServiceClient < Rails::Grpc::Client::Base
  proto_path "protos/my_service.proto"  # Proto file location
  service "MyPackage::MyService"        # Service class name
  endpoint "localhost:50051"            # gRPC endpoint
end
```

### ✅ Error Handling

```ruby
begin
  result = client.get_user(123)
rescue Rails::Grpc::Client::NotFoundError
  # 404 - resource not found
rescue Rails::Grpc::Client::InvalidArgumentError
  # 400 - invalid params
rescue Rails::Grpc::Client::UnauthenticatedError
  # 401 - auth failed
rescue Rails::Grpc::Client::GrpcError => e
  # Other gRPC errors
  Rails.logger.error("gRPC error: #{e.message}")
end
```

### ✅ Timeout Control

```ruby
# Global timeout
Rails::Grpc::Client.configure do |config|
  config.default_timeout = 10  # seconds
end

# Per-call timeout
client.call(:GetUser, user_id: 123, timeout: 2)
```

### ✅ Connection Pooling

```ruby
class UserServiceClient < Rails::Grpc::Client::Base
  proto_path "protos/user_service.proto"
  service "User::UserService"
  endpoint "localhost:50051"
  
  pool_size 10  # Maintain 10 connections
end
```

## Real-World Example: Rails + Go Microservices

### Architecture

```
┌─────────────┐      gRPC       ┌─────────────┐
│             │  ───────────>    │             │
│  Rails API  │   port 50051     │ Go Service  │
│             │  <───────────    │ (Product)   │
└─────────────┘                  └─────────────┘
      │                                  │
      │                                  │
   PostgreSQL                        MongoDB
```

### Go Service (Product Service)

```go
// main.go
package main

import (
    "context"
    "log"
    "net"
    pb "myapp/proto"
    "google.golang.org/grpc"
)

type server struct {
    pb.UnimplementedProductServiceServer
}

func (s *server) GetProduct(ctx context.Context, req *pb.GetProductRequest) (*pb.Product, error) {
    // Fetch from MongoDB
    product := &pb.Product{
        Id:    req.ProductId,
        Name:  "Sample Product",
        Price: 99.99,
    }
    return product, nil
}

func main() {
    lis, _ := net.Listen("tcp", ":50051")
    s := grpc.NewServer()
    pb.RegisterProductServiceServer(s, &server{})
    log.Println("gRPC server listening on :50051")
    s.Serve(lis)
}
```

### Rails Client

```ruby
# app/grpc_clients/product_service_client.rb
class ProductServiceClient < Rails::Grpc::Client::Base
  proto_path "protos/product_service.proto"
  service "Product::ProductService"
  endpoint ENV.fetch('PRODUCT_SERVICE_URL', 'localhost:50051')
  
  def get_product(product_id)
    call(:GetProduct, product_id: product_id)
  end
  
  def search_products(query:, page: 1, limit: 20)
    call(:SearchProducts, 
         query: query, 
         page: page, 
         limit: limit)
  end
end

# app/controllers/api/products_controller.rb
class Api::ProductsController < ApplicationController
  def show
    product = ProductServiceClient.new.get_product(params[:id])
    render json: product.to_h
  end
end
```

## Configuration

```ruby
# config/initializers/grpc.rb
Rails::Grpc::Client.configure do |config|
  config.default_timeout = 5  # seconds
end
```

## Rake Tasks

```bash
# Compile all proto files
rake grpc:compile

# Compile specific proto
rake grpc:compile[protos/user_service.proto]

# Test connection
rake grpc:test_connection[localhost:50051]
```

## Testing

```ruby
# spec/grpc_clients/user_service_client_spec.rb
RSpec.describe UserServiceClient do
  describe "#get_user" do
    it "fetches user from Go service" do
      # Mock gRPC stub
      stub = instance_double("User::UserService::Stub")
      allow(UserServiceClient).to receive(:stub).and_return(stub)
      
      # Mock response
      response = double('Response', id: 1, name: 'John', email: 'john@example.com')
      allow(stub).to receive(:get_user).and_return(response)
      
      client = UserServiceClient.new
      result = client.get_user(1)
      
      expect(result.id).to eq(1)
      expect(result.name).to eq('John')
    end
  end
end
```

## Use Cases

### 1. Offload Heavy Computation to Go

```ruby
# Rails handles API, Go handles heavy processing
class ImageProcessorClient < Rails::Grpc::Client::Base
  proto_path "protos/image_service.proto"
  service "Image::ImageService"
  endpoint "localhost:50052"
  
  def resize_image(image_data, width:, height:)
    call(:ResizeImage, 
         image_data: image_data, 
         width: width, 
         height: height)
  end
end

# Usage in Rails
processed = ImageProcessorClient.new.resize_image(
  File.read('image.jpg'),
  width: 800,
  height: 600
)
```

### 2. Multi-Service Architecture

```ruby
# User service (Go)
UserServiceClient.new.get_user(123)

# Product service (Go)
ProductServiceClient.new.get_product(456)

# Order service (Rails)
Order.create!(user_id: 123, product_id: 456)
```

### 3. Background Jobs

```ruby
class ProcessOrderJob < ApplicationJob
  def perform(order_id)
    order = Order.find(order_id)
    
    # Call Go payment service
    payment_result = PaymentServiceClient.new.process_payment(
      order_id: order.id,
      amount: order.total
    )
    
    if payment_result.success
      order.update!(status: :paid)
    end
  end
end
```

## Development Workflow

### 1. Define Proto
```bash
# protos/my_service.proto
```

### 2. Compile Proto
```bash
rake grpc:compile
```

### 3. Create Client
```ruby
# app/grpc_clients/my_service_client.rb
class MyServiceClient < Rails::Grpc::Client::Base
  # ...
end
```

### 4. Use in Rails
```ruby
MyServiceClient.new.call_method(...)
```

## Requirements

- Ruby >= 3.0
- Rails >= 6.0
- Go gRPC service running
- `grpc_tools_ruby_protoc` installed

## Installation of gRPC Tools

```bash
gem install grpc
gem install grpc-tools
```

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/vvkuzmych/rails-grpc-client.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Roadmap

- [ ] Connection pooling
- [ ] Retry with exponential backoff
- [ ] Circuit breaker pattern
- [ ] Metrics and monitoring
- [ ] Service discovery integration
- [ ] TLS/SSL support
- [ ] Streaming support (client/server/bidirectional)
- [ ] Rails generators

Created by Volodymyr Kuzmych 🚀
