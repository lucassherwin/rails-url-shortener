require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = users(:one) }

  test "new renders the login page" do
    get new_session_path
    assert_response :success
  end

  test "create with valid credentials returns 200 with redirect_url" do
    post session_path,
      params: { user: { email_address: @user.email_address, password: "password" } },
      as: :json

    assert_response :success
    body = JSON.parse(response.body)
    assert body.key?("redirect_url")
  end

  test "create sets a session cookie and creates a Session record" do
    post session_path,
      params: { user: { email_address: @user.email_address, password: "password" } },
      as: :json

    assert_response :success
    assert cookies[:session_id].present?
    assert Session.exists?(user: @user)
  end

  test "create with mixed-case email succeeds due to normalization" do
    post session_path,
      params: { user: { email_address: "ONE@EXAMPLE.COM", password: "password" } },
      as: :json

    assert_response :success
  end

  test "create with invalid password returns 401 with error body" do
    post session_path,
      params: { user: { email_address: @user.email_address, password: "wrong_password" } },
      as: :json

    assert_response :unauthorized
    body = JSON.parse(response.body)
    assert_equal [ "Invalid email address or password." ], body.dig("errors", "base")
    assert_not cookies[:session_id].present?
  end

  test "create with unknown email returns 401" do
    post session_path,
      params: { user: { email_address: "nobody@example.com", password: "password" } },
      as: :json

    assert_response :unauthorized
    body = JSON.parse(response.body)
    assert body.dig("errors", "base").present?
  end

  test "create with empty params returns 400 due to missing parameter" do
    post session_path, params: {}, as: :json
    assert_response :bad_request
  end

  test "destroy terminates session and redirects to login with 303" do
    sign_in_as(@user)
    delete session_path

    assert_response :see_other
    assert_redirected_to new_session_path
    assert_not cookies[:session_id].present?
  end

  test "destroy when unauthenticated redirects to login" do
    delete session_path
    assert_redirected_to new_session_path
  end
end
