class ParkingRequestsController < ApplicationController
  before_action :require_admin, only: :decision
  def create
    return head :forbidden if current_user.admin?
    request_record = current_user.parking_requests.new(params.require(:parking_request).permit(:kind, :plate, :visit_date, :spot))
    if request_record.save
      redirect_to root_path, notice: 'Request submitted successfully.', status: :see_other
    else
      redirect_to root_path, alert: request_record.errors.full_messages.to_sentence, status: :see_other
    end
  rescue ActiveRecord::RecordNotUnique
    redirect_to root_path, alert: 'This spot is already reserved.', status: :see_other
  end
  def decision
    record = ParkingRequest.find(params[:id])
    status = params[:status]
    return head :unprocessable_entity unless %w[approved rejected].include?(status)
    record.with_lock do
      if record.status != 'pending'
        redirect_to root_path, alert: 'This request has already been reviewed.', status: :see_other
      elsif record.visitor? && status == 'approved' && record.visit_date < Date.current
        redirect_to root_path, alert: 'Cannot approve a past reservation.', status: :see_other
      elsif record.update(status: status)
        redirect_to root_path, notice: "Request #{status}.", status: :see_other
      else
        redirect_to root_path, alert: record.errors.full_messages.to_sentence, status: :see_other
      end
    end
  end
end
