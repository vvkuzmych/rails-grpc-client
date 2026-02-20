# Go gRPC User Service Example

Simple Go service to test `rails-grpc-client` gem.

## Setup

```bash
cd examples/go_service

# Initialize Go module
go mod init user-service

# Install dependencies
go get google.golang.org/grpc
go get google.golang.org/grpc/codes
go get google.golang.org/grpc/status
go get google.golang.org/protobuf/types/known/timestamppb

# Generate proto
protoc --go_out=. --go_opt=paths=source_relative \
       --go-grpc_out=. --go-grpc_opt=paths=source_relative \
       ../user_service.proto
```

## Run

```bash
go run main.go

# Output:
# 🚀 Go gRPC User Service listening on :50051
```

## Test with grpcurl

```bash
# Install grpcurl
brew install grpcurl

# List services
grpcurl -plaintext localhost:50051 list

# Get user
grpcurl -plaintext -d '{"user_id": 1}' localhost:50051 user.UserService/GetUser

# List users
grpcurl -plaintext -d '{"page": 1, "per_page": 10}' localhost:50051 user.UserService/ListUsers
```

## Test from Rails

```ruby
# In Rails console
require 'rails/grpc/client'

class UserClient < Rails::Grpc::Client::Base
  proto_path "examples/user_service.proto"
  service "User::UserService"
  endpoint "localhost:50051"
  
  def get_user(id)
    call(:GetUser, user_id: id)
  end
end

client = UserClient.new
user = client.get_user(1)
puts "#{user.name} - #{user.email}"
```

## API

### GetUser
```bash
grpcurl -plaintext -d '{"user_id": 1}' localhost:50051 user.UserService/GetUser
# Response: {"id": 1, "name": "John Doe", "email": "john@example.com", "role": "admin"}
```

### ListUsers
```bash
grpcurl -plaintext -d '{"page": 1, "per_page": 10}' localhost:50051 user.UserService/ListUsers
# Response: {"users": [...], "total": 3, "page": 1, "total_pages": 1}
```

### CreateUser
```bash
grpcurl -plaintext -d '{"name": "Alice", "email": "alice@example.com", "password": "secret", "role": "user"}' localhost:50051 user.UserService/CreateUser
# Response: {"id": 4, "name": "Alice", "email": "alice@example.com", "role": "user"}
```

## Architecture

```
Rails App (Ruby)  ←→  gRPC (port 50051)  ←→  Go Service
     │                                            │
     │                                            │
 PostgreSQL                                   MongoDB
```

This demonstrates a hybrid architecture where Rails handles HTTP API, and Go handles specific microservices (e.g., users, payments, analytics).
