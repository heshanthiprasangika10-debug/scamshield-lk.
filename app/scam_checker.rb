# Rule-based scam detector for English and Sinhala messages.
class ScamChecker
  Finding = Data.define(:title, :advice, :points)
  Result = Data.define(:score, :level, :findings, :matches, :links)

  # title, points, advice, pattern
  TEXT_RULES = [
    [ "Asks for OTP, PIN or password", 35, "Never share these, even with someone who says they are from your bank.",
      /\b(?:otp|pin|password|cvv)\b|රහස් අංකය|මුරපදය/i ],
    [ "Promises a prize or easy money", 25, "You cannot win a competition you did not enter.",
      /\b(?:winner|won|prize|lottery|free money|jackpot)\b|ත්\u200D?යාග|ලොතරැයි|දිනුම්/i ],
    [ "Pressures you to act fast", 20, "Stop and verify first. Scammers do not want you to think.",
      /\b(?:urgent|immediately|blocked|suspended|expires?)\b|හදිසි|වහාම|අත්හිටු|අවහිර/i ],
    [ "Asks you to pay or send money", 30, "Do not pay a fee to receive a prize, job, loan or parcel.",
      /\b(?:processing fee|registration fee|send money|advance payment|deposit now)\b|ගාස්තු|මුදල් එවන්න/i ],
    [ "Offers a suspicious job", 20, "Check the company yourself before replying.",
      /\b(?:work from home|part[- ]time job|daily income|earn (?:rs|lkr))\b|ගෙදර ඉ(?:ඳන්|දන්)/i ],
    [ "Mentions a parcel or delivery problem", 10, "Check with the courier using their official number.",
      /\b(?:parcel|courier|customs)\b|පාර්සල/i ]
  ].freeze

  LINK_PATTERN = %r{(?:https?://|www\.)[^\s<>"]+|\b(?:bit\.ly|tinyurl\.com|t\.co|cutt\.ly)/[^\s<>"]+}i
  SHORTENERS = %w[bit.ly tinyurl.com t.co cutt.ly].freeze
  RISKY_ENDINGS = %w[.xyz .top .click .tk .icu].freeze

  # Brand word => official domains. Check these before adding more.
  BRANDS = {
    "boc" => %w[boc.lk],
    "peoplesbank" => %w[peoplesbank.lk],
    "combank" => %w[combank.lk],
    "sampath" => %w[sampath.lk],
    "dialog" => %w[dialog.lk],
    "mobitel" => %w[mobitel.lk]
  }.freeze

  def self.check(text)
    new(text).check
  end

  def initialize(text)
    @text = text.to_s
    @findings = []
    @matches = []
  end

  def check
    check_words
    links = @text.scan(LINK_PATTERN).map { |link| link.sub(/[.,!?)]+\z/, "") }
    check_links(links)
    score = [ @findings.sum(&:points), 100 ].min

    Result.new(score: score, level: level_for(score), findings: @findings, matches: @matches.uniq, links: links)
  end

  private

  def check_words
    TEXT_RULES.each do |title, points, advice, pattern|
      found = @text.scan(pattern)
      next if found.empty?

      @matches.concat(found)
      add(title, points, advice)
    end
  end

  def check_links(links)
    return if links.empty?

    hosts = links.map { |link| host_of(link) }

    add("Uses a shortened link", 20, "The real website is hidden. Do not open it.") if hosts.any? { |h| SHORTENERS.include?(h) }
    add("Uses an unsecured http link", 10, "Do not type private details on this page.") if links.any? { |l| l.downcase.start_with?("http://") }
    add("Link goes to a number address", 35, "Real companies use names, not IP addresses.") if hosts.any? { |h| h.match?(/\A\d{1,3}(?:\.\d{1,3}){3}\z/) }
    add("Link hides its real address with @", 35, "The website is the part after the @ sign.") if links.any? { |l| authority_of(l).include?("@") }
    add("Link may use look-alike letters", 30, "Type the official address yourself.") if hosts.any? { |h| h.include?("xn--") }
    add("Link has an unusual ending", 20, "Be careful with unfamiliar website endings.") if hosts.any? { |h| h.end_with?(*RISKY_ENDINGS) }
    add("Link may be imitating a known company", 40, "Open the official app or website instead.") if hosts.any? { |h| imitation?(h) }
  end

  def authority_of(link)
    link.sub(%r{\Ahttps?://}i, "").split(%r{[/?#]}).first.to_s
  end

  def host_of(link)
    authority_of(link).split("@").last.to_s.split(":").first.to_s.downcase.delete_prefix("www.")
  end

  def imitation?(host)
    words = host.split(/[.\-]/)

    BRANDS.any? do |brand, domains|
      words.include?(brand) && domains.none? { |d| host == d || host.end_with?(".#{d}") }
    end
  end

  def add(title, points, advice)
    @findings << Finding.new(title: title, points: points, advice: advice)
  end

  def level_for(score)
    return "high" if score >= 50
    return "medium" if score >= 20

    "low"
  end
end
