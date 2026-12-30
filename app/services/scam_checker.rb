class ScamChecker
  RULES = {
    "Asks for OTP, PIN or password" => /\b(otp|pin|password|cvv)\b/i,
    "Promises a prize or easy money" => /\b(winner|won|prize|lottery|free money)\b/i,
    "Pressures you to act fast" => /\b(urgent|immediately|blocked|suspended|expires)\b/i,
    "Uses a shortened link" => %r{\b(bit\.ly|tinyurl\.com|t\.co|cutt\.ly)/}i,
    "Uses an unsecured http link" => %r{http://}i
  }

  def self.check(text)
    RULES.select { |_reason, pattern| text.match?(pattern) }.keys
  end
end
