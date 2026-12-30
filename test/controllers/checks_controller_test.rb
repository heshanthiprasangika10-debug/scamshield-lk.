require "test_helper"

class ChecksControllerTest < ActionDispatch::IntegrationTest
  test "shows the page" do
    get root_url
    assert_response :success
  end

  test "finds warning signs" do
    post root_url, params: { message: "URGENT! Send your OTP" }
    assert_select "li", 2
  end
end
