package main

import (
	"context"
	"fmt"
	"log"
	"net"

	"google.golang.org/grpc"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

// Simple in-memory storage
var users = map[int64]*User{
	1: {Id: 1, Name: "John Doe", Email: "john@example.com", Role: "admin"},
	2: {Id: 2, Name: "Jane Smith", Email: "jane@example.com", Role: "user"},
	3: {Id: 3, Name: "Bob Johnson", Email: "bob@example.com", Role: "user"},
}
var nextID int64 = 4

type server struct {
	UnimplementedUserServiceServer
}

func (s *server) GetUser(ctx context.Context, req *GetUserRequest) (*GetUserResponse, error) {
	user, exists := users[req.UserId]
	if !exists {
		return nil, status.Error(codes.NotFound, fmt.Sprintf("User with ID %d not found", req.UserId))
	}

	return &GetUserResponse{
		Id:    user.Id,
		Name:  user.Name,
		Email: user.Email,
		Role:  user.Role,
	}, nil
}

func (s *server) ListUsers(ctx context.Context, req *ListUsersRequest) (*ListUsersResponse, error) {
	var userList []*User
	for _, user := range users {
		// Simple filtering
		if req.Role != "" && user.Role != req.Role {
			continue
		}
		userList = append(userList, user)
	}

	// Simple pagination
	start := int(req.Page-1) * int(req.PerPage)
	end := start + int(req.PerPage)
	
	if start >= len(userList) {
		start = len(userList)
	}
	if end > len(userList) {
		end = len(userList)
	}
	
	pagedUsers := userList[start:end]
	totalPages := (len(userList) + int(req.PerPage) - 1) / int(req.PerPage)

	return &ListUsersResponse{
		Users:      pagedUsers,
		Total:      int32(len(userList)),
		Page:       req.Page,
		TotalPages: int32(totalPages),
	}, nil
}

func (s *server) CreateUser(ctx context.Context, req *CreateUserRequest) (*CreateUserResponse, error) {
	if req.Name == "" || req.Email == "" {
		return nil, status.Error(codes.InvalidArgument, "Name and email are required")
	}

	user := &User{
		Id:    nextID,
		Name:  req.Name,
		Email: req.Email,
		Role:  req.Role,
	}
	
	users[nextID] = user
	nextID++

	return &CreateUserResponse{
		Id:    user.Id,
		Name:  user.Name,
		Email: user.Email,
		Role:  user.Role,
	}, nil
}

func (s *server) UpdateUser(ctx context.Context, req *UpdateUserRequest) (*UpdateUserResponse, error) {
	user, exists := users[req.UserId]
	if !exists {
		return nil, status.Error(codes.NotFound, "User not found")
	}

	if req.Name != "" {
		user.Name = req.Name
	}
	if req.Email != "" {
		user.Email = req.Email
	}
	if req.Role != "" {
		user.Role = req.Role
	}

	return &UpdateUserResponse{
		Id:    user.Id,
		Name:  user.Name,
		Email: user.Email,
		Role:  user.Role,
	}, nil
}

func (s *server) DeleteUser(ctx context.Context, req *DeleteUserRequest) (*DeleteUserResponse, error) {
	_, exists := users[req.UserId]
	if !exists {
		return nil, status.Error(codes.NotFound, "User not found")
	}

	delete(users, req.UserId)

	return &DeleteUserResponse{
		Success: true,
		Message: "User deleted successfully",
	}, nil
}

func main() {
	lis, err := net.Listen("tcp", ":50051")
	if err != nil {
		log.Fatalf("Failed to listen: %v", err)
	}

	s := grpc.NewServer()
	RegisterUserServiceServer(s, &server{})

	log.Println("🚀 Go gRPC User Service listening on :50051")
	if err := s.Serve(lis); err != nil {
		log.Fatalf("Failed to serve: %v", err)
	}
}
