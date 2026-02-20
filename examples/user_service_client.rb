# Example: User Service Client
# 
# This example shows how to create a Rails client for a Go gRPC user service

require 'rails/grpc/client'

class UserServiceClient < Rails::Grpc::Client::Base
  proto_path "examples/user_service.proto"
  service "User::UserService"
  endpoint ENV.fetch('USER_SERVICE_URL', 'localhost:50051')
  
  def get_user(user_id)
    call(:GetUser, user_id: user_id)
  end
  
  def list_users(page: 1, per_page: 20, search: nil, role: nil)
    params = { page: page, per_page: per_page }
    params[:search] = search if search
    params[:role] = role if role
    
    call(:ListUsers, **params)
  end
  
  def create_user(name:, email:, password:, role: 'user')
    call(:CreateUser, 
         name: name, 
         email: email, 
         password: password, 
         role: role)
  end
  
  def update_user(user_id, name: nil, email: nil, role: nil)
    params = { user_id: user_id }
    params[:name] = name if name
    params[:email] = email if email
    params[:role] = role if role
    
    call(:UpdateUser, **params)
  end
  
  def delete_user(user_id)
    call(:DeleteUser, user_id: user_id)
  end
end

# Usage example in Rails controller
class Api::UsersController < ApplicationController
  before_action :set_client
  
  def show
    user = @client.get_user(params[:id])
    render json: {
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role
    }
  rescue Rails::Grpc::Client::NotFoundError
    render json: { error: 'User not found' }, status: :not_found
  end
  
  def index
    result = @client.list_users(
      page: params[:page] || 1,
      per_page: params[:per_page] || 20,
      search: params[:search],
      role: params[:role]
    )
    
    render json: {
      users: result.users.map(&:to_h),
      meta: {
        total: result.total,
        page: result.page,
        total_pages: result.total_pages
      }
    }
  end
  
  def create
    user = @client.create_user(
      name: params[:name],
      email: params[:email],
      password: params[:password],
      role: params[:role]
    )
    
    render json: user.to_h, status: :created
  rescue Rails::Grpc::Client::InvalidArgumentError => e
    render json: { error: e.message }, status: :unprocessable_entity
  end
  
  private
  
  def set_client
    @client = UserServiceClient.new
  end
end
