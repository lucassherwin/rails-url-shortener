require "test_helper"

class ShortUrlsControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    @user = users(:one)
    @other_user = users(:two)
  end

  # =========================================================
  # index (requires authentication)
  # =========================================================

  test "index redirects unauthenticated user to login" do
    get short_urls_path
    assert_redirected_to new_session_path
  end

  test "index returns 200 for authenticated user" do
    sign_in_as(@user)
    get short_urls_path, as: :json
    assert_response :success
  end

  test "index returns user's URLs as JSON" do
    sign_in_as(@user)
    url = ShortUrl.create!(user: @user, long_url: "https://example.com", alias: "abc123")

    get short_urls_path, as: :json
    assert_response :success

    ids = JSON.parse(response.body).map { |u| u["id"] }
    assert_includes ids, url.id
  end

  test "index JSON response contains expected fields and omits sensitive ones" do
    sign_in_as(@user)
    ShortUrl.create!(user: @user, long_url: "https://example.com", alias: "flds01")

    get short_urls_path, as: :json
    assert_response :success

    first = JSON.parse(response.body).first
    %w[id alias long_url expires_at created_at clicks_count].each do |field|
      assert first.key?(field), "Expected field #{field} in response"
    end
    refute first.key?("user_id")
    refute first.key?("guest_token")
  end

  test "index returns only the current user's URLs" do
    sign_in_as(@user)
    own_url   = ShortUrl.create!(user: @user,       long_url: "https://mine.com",   alias: "mine01")
    other_url = ShortUrl.create!(user: @other_user, long_url: "https://theirs.com", alias: "theirs1")

    get short_urls_path, as: :json
    assert_response :success

    ids = JSON.parse(response.body).map { |u| u["id"] }
    assert_includes ids, own_url.id
    refute_includes ids, other_url.id
  end

  test "index returns at most 10 URLs" do
    sign_in_as(@user)
    11.times { |i| ShortUrl.create!(user: @user, long_url: "https://example.com/#{i}", alias: "lmt#{i}aaa") }

    get short_urls_path, as: :json
    assert_response :success
    assert JSON.parse(response.body).length <= 10
  end

  # =========================================================
  # recent (no auth required)
  # =========================================================

  test "recent returns authenticated user's URLs as JSON" do
    sign_in_as(@user)
    url = ShortUrl.create!(user: @user, long_url: "https://recent.com", alias: "rec001")

    get recent_short_urls_path, as: :json
    assert_response :success

    ids = JSON.parse(response.body).map { |u| u["id"] }
    assert_includes ids, url.id
  end

  test "recent returns guest URLs after create seeds the session token" do
    post short_urls_path,
      params: { short_url: { long_url: "https://guest-flow.com" } },
      as: :json
    assert_response :created

    get recent_short_urls_path, as: :json
    assert_response :success
    assert JSON.parse(response.body).length >= 1
  end

  test "recent returns empty array for anonymous user with no session token" do
    get recent_short_urls_path, as: :json
    assert_response :success
    assert_equal [], JSON.parse(response.body)
  end

  test "recent returns at most 10 URLs" do
    sign_in_as(@user)
    11.times { |i| ShortUrl.create!(user: @user, long_url: "https://example.com/#{i}", alias: "rec#{i}xxx") }

    get recent_short_urls_path, as: :json
    assert_response :success
    assert JSON.parse(response.body).length <= 10
  end

  # =========================================================
  # redirect
  # =========================================================

  test "redirect with valid alias redirects to long_url" do
    url = ShortUrl.create!(long_url: "https://destination.com", alias: "redir1")
    get short_url_redirect_path(alias: url.alias)
    assert_redirected_to "https://destination.com"
  end

  test "redirect enqueues TrackClickJob" do
    url = ShortUrl.create!(long_url: "https://destination.com", alias: "redir2")

    assert_enqueued_with(job: TrackClickJob) do
      get short_url_redirect_path(alias: url.alias)
    end
  end

  test "redirect with invalid alias returns 404 with plain text message" do
    get short_url_redirect_path(alias: "nonexistent")
    assert_response :not_found
    assert_equal "Short URL not found", response.body
  end

  test "redirect does not require authentication" do
    url = ShortUrl.create!(long_url: "https://open.com", alias: "open01")
    get short_url_redirect_path(alias: url.alias)
    assert_response :redirect
    refute_equal new_session_path, response.location
  end

  # =========================================================
  # create
  # =========================================================

  test "create by authenticated user returns 201 with URL object" do
    sign_in_as(@user)

    assert_difference "ShortUrl.count", 1 do
      post short_urls_path,
        params: { short_url: { long_url: "https://created.com" } },
        as: :json
    end

    assert_response :created
    body = JSON.parse(response.body)
    assert body["alias"].present?
    assert_equal "https://created.com", body["long_url"]
  end

  test "create by authenticated user associates the URL with that user" do
    sign_in_as(@user)
    post short_urls_path, params: { short_url: { long_url: "https://owned.com" } }, as: :json

    assert_response :created
    created = ShortUrl.find(JSON.parse(response.body)["id"])
    assert_equal @user.id, created.user_id
  end

  test "create by authenticated user with custom alias uses that alias" do
    sign_in_as(@user)
    post short_urls_path,
      params: { short_url: { long_url: "https://custom.com", alias: "mycustom" } },
      as: :json

    assert_response :created
    assert_equal "mycustom", JSON.parse(response.body)["alias"]
  end

  test "create by authenticated user with expires_at persists it" do
    sign_in_as(@user)
    expires = 1.week.from_now.iso8601

    post short_urls_path,
      params: { short_url: { long_url: "https://expires.com", expires_at: expires } },
      as: :json

    assert_response :created
    created = ShortUrl.find(JSON.parse(response.body)["id"])
    assert_not_nil created.expires_at
  end

  test "create by guest sets guest_token and leaves user_id nil" do
    assert_difference "ShortUrl.count", 1 do
      post short_urls_path,
        params: { short_url: { long_url: "https://guest-created.com" } },
        as: :json
    end

    assert_response :created
    created = ShortUrl.find(JSON.parse(response.body)["id"])
    assert_nil created.user_id
    assert created.guest_token.present?
  end

  test "create by guest on second request reuses the same guest_token" do
    post short_urls_path, params: { short_url: { long_url: "https://guest1.com" } }, as: :json
    assert_response :created
    first_token = ShortUrl.find(JSON.parse(response.body)["id"]).guest_token

    post short_urls_path, params: { short_url: { long_url: "https://guest2.com" } }, as: :json
    assert_response :created
    second_token = ShortUrl.find(JSON.parse(response.body)["id"]).guest_token

    assert_equal first_token, second_token
  end

  test "create with invalid long_url returns 422 with errors array" do
    sign_in_as(@user)

    assert_no_difference "ShortUrl.count" do
      post short_urls_path,
        params: { short_url: { long_url: "not-a-url" } },
        as: :json
    end

    assert_response :unprocessable_entity
    body = JSON.parse(response.body)
    assert body["errors"].is_a?(Array)
    assert body["errors"].any? { |e| e.include?("valid URL") }
  end

  test "create with blank long_url returns 422" do
    sign_in_as(@user)

    assert_no_difference "ShortUrl.count" do
      post short_urls_path, params: { short_url: { long_url: "" } }, as: :json
    end

    assert_response :unprocessable_entity
  end

  test "create with duplicate alias returns 422" do
    ShortUrl.create!(long_url: "https://taken.com", alias: "taken1")
    sign_in_as(@user)

    assert_no_difference "ShortUrl.count" do
      post short_urls_path,
        params: { short_url: { long_url: "https://another.com", alias: "taken1" } },
        as: :json
    end

    assert_response :unprocessable_entity
    body = JSON.parse(response.body)
    assert body["errors"].any? { |e| e.downcase.include?("alias") }
  end

  test "create with alias containing invalid characters returns 422" do
    sign_in_as(@user)

    assert_no_difference "ShortUrl.count" do
      post short_urls_path,
        params: { short_url: { long_url: "https://valid.com", alias: "bad alias!" } },
        as: :json
    end

    assert_response :unprocessable_entity
  end

  # =========================================================
  # destroy
  # =========================================================

  test "destroy deletes the URL and redirects to index" do
    sign_in_as(@user)
    url = ShortUrl.create!(user: @user, long_url: "https://delete-me.com", alias: "del001")

    assert_difference "ShortUrl.count", -1 do
      delete short_url_path(url)
    end

    assert_redirected_to short_urls_path
  end

  test "destroy sets flash notice" do
    sign_in_as(@user)
    url = ShortUrl.create!(user: @user, long_url: "https://delete-me.com", alias: "del002")

    delete short_url_path(url)
    assert_equal "Short URL deleted.", flash[:notice]
  end

  test "destroy returns 404 when URL belongs to another user" do
    sign_in_as(@user)
    other_url = ShortUrl.create!(user: @other_user, long_url: "https://not-mine.com", alias: "del003")

    delete short_url_path(other_url)
    assert_response :not_found
  end
end
