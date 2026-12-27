#!/usr/bin/env ruby

require "yaml"

require "json"
require "net/http"

allow_listed_emails = %w[
  onet.pl poczta.onet.pl fastmail.fm hushmail.com
  hush.ai hush.com hushmail.me naver.com qq.com example.com
  yandex.net gmx.com gmx.es webdesignspecialist.com.au vp.com
  onit.com asics.com freemail.hu 139.com mail2world.com slmail.me
  zoho.com zoho.in simplelogin.com simplelogin.fr simplelogin.co
  simplelogin.io aleeas.com slmails.com silomails.com slmail.me
  passinbox.com passfwd.com passmail.com passmail.net
  duck.com mozmail.com dralias.com 8alias.com 8shield.net
  mailinblack.com anonaddy.com anonaddy.me addy.io privaterelay.appleid.com appleid.com
  net.ua kommespaeter.de alpenjodel.de ac.id biz.id co.id desa.id go.id mil.id my.id net.id or.id ponpes.id sch.id web.id directbox.com embarqmail.com
  unlimit.com reallyfast.info dreamhost.com ecmail.com google.com
  lilo.org wayza.com ybb.ne.jp home.ne.jp tnc.ne.jp zaq.ne.jp
  amazon.com amazonaws.com comcast.com debian.org firefox.com kroger.com namecheap.com
  sony.com ticketmaster.com tulane.edu twitter.com whatsapp.com zendesk.com
  126.com 189.cn bigmir.net q.com rr.com sohu.com wo.com.cn yeah.net
  xmail.com
  edu.my nus.edu.sg uhd.edu bryant.edu apeejay.edu californiacolleges.edu benilde.edu.ph marun.edu.tr
  untels.edu.pe wzut.edu.cn blackpoolsixth.ac.uk dallas.gov hackney.gov.uk incirliova.bel.tr gra.gov.gy
]

# Domains that the disposable project has reviewed and found not to be disposable
whitelist_url = "https://raw.githubusercontent.com/disposable/disposable/master/whitelist.txt"
whitelist = Net::HTTP.get_response(URI.parse(whitelist_url))
whitelist.value # raises unless the response is a success
allow_listed_emails += whitelist.body.lines.map { |line| line.sub(/#.*/, "").strip.downcase }.reject(&:empty?)

existing_emails = File.open("config/disposable_email_domains.txt") { |f| f.read.split("\n") }

remote_emails = [
  "https://raw.githubusercontent.com/FGRibreau/mailchecker/master/list.txt",
  "https://raw.githubusercontent.com/disposable/disposable-email-domains/master/domains.txt"
].flat_map do |url|
  resp = Net::HTTP.get_response(URI.parse(url))

  resp.body.split("\n").flatten.map(&:downcase)
end

deny_listed_tlds = %w[me ml id]

result_emails = (existing_emails + remote_emails).map(&:strip) - allow_listed_emails
result_emails = result_emails.map do |line|
  ts = line.chomp.split(".")
  next if ts.empty?

  if ts.last.size == 2 && !deny_listed_tlds.include?(ts.last)
    ts.last(3).join(".")
  else
    ts.last(2).join(".")
  end
end.compact.uniq.sort
result_emails -= allow_listed_emails

File.open("config/disposable_email_domains.txt", "w") { |f| f.puts(result_emails) }
