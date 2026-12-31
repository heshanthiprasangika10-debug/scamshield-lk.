require "test_helper"

class ChecksControllerTest < ActionDispatch::IntegrationTest
  test "shows the page" do
    get root_url

    assert_response :success
    assert_select ".result", 0
  end

  test "shows warning signs" do
    post root_url, params: { message: "URGENT! Send your OTP" }

    assert_select ".findings li", 2
    assert_select ".result.high"
  end

  test "fills the box with an example" do
    get root_url(example: "safe")

    assert_select "textarea", /meeting/
  end

  test "does not run HTML from a message" do
    post root_url, params: { message: "OTP <script>alert(1)</script>" }

    assert_select ".message script", 0
  end
end
