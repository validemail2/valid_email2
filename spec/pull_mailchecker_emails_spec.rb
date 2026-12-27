require "spec_helper"
require "net/http"
require "tmpdir"

describe "pull_mailchecker_emails.rb" do
  let(:script) { File.expand_path("../pull_mailchecker_emails.rb", __dir__) }

  def pull(existing:, source:, whitelist: "")
    allow(Net::HTTP).to receive(:get_response) do |uri|
      double(body: uri.path.end_with?("/whitelist.txt") ? whitelist : source, value: nil)
    end

    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, "config"))
      File.write(File.join(dir, "config/disposable_email_domains.txt"), existing)

      Dir.chdir(dir) { load script }

      File.read(File.join(dir, "config/disposable_email_domains.txt")).split("\n")
    end
  end

  it "skips blank lines in the source lists" do
    expect(pull(existing: "existing.com\n", source: "foo.com\n\nbar.com\n")).to eq(%w[bar.com existing.com foo.com])
  end

  it "removes the domains in the whitelist of the disposable project" do
    whitelist = "# reviewed\n\nFoo.com # expires on 2030-01-01\nexisting.com\n"

    expect(pull(existing: "existing.com\n", source: "foo.com\nbar.com\n", whitelist: whitelist)).to eq(%w[bar.com])
  end
end
