require 'test_helper'
class ParkingFlowTest < ActionDispatch::IntegrationTest
  setup do
    @student = User.create!(name: 'Test student', email: 's@test.example', role: 'student', password: 'test123456')
    @admin = User.create!(name: 'Test admin', email: 'a@test.example', role: 'admin', password: 'test123456')
  end
  def sign_in(user)
    post login_path, params: { email: user.email, password: 'test123456' }
  end
  test 'permit, admin approval and status' do
    sign_in(@student)
    post parking_requests_path, params: {parking_request: {kind: 'permit', plate: 'ABC 123'}}
    r = @student.parking_requests.last
    assert_equal 'pending', r.status
    patch decision_parking_request_path(r), params: {status: 'approved'}
    assert_response :forbidden
    delete logout_path
    sign_in(@admin)
    patch decision_parking_request_path(r), params: {status: 'approved'}
    assert_equal 'approved', r.reload.status
    get root_path
    assert_response :success
  end
  test 'visitor collision blocked and rejected slot becomes free' do
    sign_in(@student)
    data = {kind: 'visitor', plate: 'VIS 100', visit_date: Date.current + 1, spot: 'V01'}
    post parking_requests_path, params: {parking_request: data}
    r = @student.parking_requests.last
    assert_no_difference('ParkingRequest.count') do
      post parking_requests_path, params: {parking_request: data}
    end
    delete logout_path
    sign_in(@admin)
    patch decision_parking_request_path(r), params: {status: 'rejected'}
    assert_equal 'rejected', r.reload.status
    delete logout_path
    sign_in(@student)
    assert_difference('ParkingRequest.count', 1) do
      post parking_requests_path, params: {parking_request: data}
    end
  end
end
