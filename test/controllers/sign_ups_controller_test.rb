require "test_helper"

class SignUpsControllerTest < ActionDispatch::IntegrationTest
  test "new renders registration form" do
    get new_sign_up_path
    assert_response :success
  end

  test "create with valid params creates user and returns redirect_url" do
    assert_difference "User.count", 1 do
      post sign_up_path,
        params: {
          user: {
            first_name:    "Jane",
            last_name:     "Doe",
            email_address: "jane@example.com",
            username:      "janedoe",
            password:      "securepassword"
          }
        },
        as: :json
    end

    assert_response :success
    body = JSON.parse(response.body)
    assert body.key?("redirect_url")
  end

  test "create starts a new session on success" do
    post sign_up_path,
      params: {
        user: {
          first_name:    "Jane",
          last_name:     "Doe",
          email_address: "jane@example.com",
          username:      "janedoe",
          password:      "securepassword"
        }
      },
      as: :json

    assert_response :success
    assert cookies[:session_id].present?
  end

  test "create with duplicate email returns 422" do
    assert_no_difference "User.count" do
      post sign_up_path,
        params: {
          user: {
            first_name:    "Alice",
            last_name:     "Clone",
            email_address: users(:one).email_address,
            username:      "alice_clone",
            password:      "password"
          }
        },
        as: :json
    end

    assert_response :unprocessable_entity
    body = JSON.parse(response.body)
    assert body["errors"].present?
  end

  test "create with missing first_name returns 422 with field error" do
    assert_no_difference "User.count" do
      post sign_up_path,
        params: {
          user: {
            last_name:     "Doe",
            email_address: "new@example.com",
            username:      "newuser",
            password:      "password"
          }
        },
        as: :json
    end

    assert_response :unprocessable_entity
    body = JSON.parse(response.body)
    assert body["errors"].key?("first_name")
  end

  test "create with missing username returns 422 with field error" do
    assert_no_difference "User.count" do
      post sign_up_path,
        params: {
          user: {
            first_name:    "Jane",
            last_name:     "Doe",
            email_address: "jane2@example.com",
            password:      "password"
          }
        },
        as: :json
    end

    assert_response :unprocessable_entity
    body = JSON.parse(response.body)
    assert body["errors"].key?("username")
  end

  test "create with missing password returns 422" do
    assert_no_difference "User.count" do
      post sign_up_path,
        params: {
          user: {
            first_name:    "Jane",
            last_name:     "Doe",
            email_address: "jane3@example.com",
            username:      "janedoe3"
          }
        },
        as: :json
    end

    assert_response :unprocessable_entity
  end

  test "create with blank email returns 422" do
    assert_no_difference "User.count" do
      post sign_up_path,
        params: {
          user: {
            first_name:    "Jane",
            last_name:     "Doe",
            email_address: "",
            username:      "janedoe4",
            password:      "password"
          }
        },
        as: :json
    end

    assert_response :unprocessable_entity
  end
end
