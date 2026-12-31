class ChecksController < ApplicationController
  MAX_LENGTH = 5000

  EXAMPLES = {
    "prize" => "URGENT! You won a prize. Send your OTP to http://bit.ly/abc",
    "sinhala" => "ඔබට ත්‍යාගයක් ලැබී ඇත. වහාම ගාස්තුව ගෙවන්න.",
    "bank" => "Your account is blocked. Verify now: http://boc-secure.xyz/login",
    "safe" => "Hi, are we still meeting at 3 pm tomorrow?"
  }.freeze

  def index
    @message = (params[:message].presence || EXAMPLES[params[:example]]).to_s[0, MAX_LENGTH]
    @result = ScamChecker.check(@message) if request.post? && @message.present?
  end
end
