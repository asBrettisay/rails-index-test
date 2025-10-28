require "test_helper"

class TinLookupsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get tin_lookups_index_url
    assert_response :success
  end

  test "should get create" do
    get tin_lookups_create_url
    assert_response :success
  end
end
