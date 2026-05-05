require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "index renders successfully when not authenticated" do
    get root_path
    assert_response :success
  end

  test "index renders successfully when authenticated" do
    sign_in_as(users(:one))
    get root_path
    assert_response :success
  end

  test "index does not redirect unauthenticated visitors" do
    get root_path
    assert_response :success
    refute_equal 302, response.status
  end
end
