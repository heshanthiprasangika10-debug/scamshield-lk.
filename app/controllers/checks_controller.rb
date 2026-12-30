class ChecksController < ApplicationController
  def index
    @message = params[:message].to_s
    @reasons = ScamChecker.check(@message) if request.post?
  end
end
