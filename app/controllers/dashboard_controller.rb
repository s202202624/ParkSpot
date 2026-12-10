class DashboardController < ApplicationController
  def index
    @date = Date.iso8601(params[:date].to_s) rescue Date.current
    @requests = if current_user.admin?
      ParkingRequest.includes(:user).order(created_at: :desc)
    else
      current_user.parking_requests.order(created_at: :desc)
    end
    @approved = ParkingRequest.where(kind: 'visitor', visit_date: @date, status: 'approved').pluck(:spot)
    @pending = ParkingRequest.where(kind: 'visitor', visit_date: @date, status: 'pending').pluck(:spot)
  end
end
