require "test_helper"

class ScamCheckerTest < ActiveSupport::TestCase
  test "scores an obvious scam as high risk" do
    result = ScamChecker.check("URGENT! You won a prize. Send your OTP to http://bit.ly/abc")

    assert_equal "high", result.level
    assert_equal 100, result.score
  end

  test "detects Sinhala scam words" do
    result = ScamChecker.check("ඔබට ත්‍යාගයක් ලැබී ඇත. වහාම ගාස්තුව ගෙවන්න.")

    assert_equal 3, result.findings.size
    assert_equal "high", result.level
  end

  test "detects a fake bank link" do
    titles = ScamChecker.check("Login at http://boc-secure.xyz/login").findings.map(&:title)

    assert_includes titles, "Link may be imitating a known company"
  end

  test "allows an official bank link" do
    assert_empty ScamChecker.check("Visit https://www.boc.lk for details.").findings
  end

  test "keeps a normal message low risk" do
    result = ScamChecker.check("Are we still meeting at 3 pm tomorrow?")

    assert_equal 0, result.score
    assert_equal "low", result.level
  end
end
