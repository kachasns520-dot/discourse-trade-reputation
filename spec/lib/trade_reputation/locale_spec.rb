# frozen_string_literal: true

describe TradeReputation do
  def flatten_keys(hash, prefix = nil)
    hash.flat_map do |key, value|
      full_key = prefix ? "#{prefix}.#{key}" : key.to_s
      value.is_a?(Hash) ? flatten_keys(value, full_key) : full_key
    end
  end

  def load_locale(path)
    YAML.load_file(Rails.root.join("plugins/discourse-trade-reputation/config/locales/#{path}"))
  end

  it "has exactly the same client-side keys in en and zh_CN" do
    en = load_locale("client.en.yml")["en"]
    zh = load_locale("client.zh_CN.yml")["zh_CN"]

    expect(flatten_keys(zh).sort).to eq(flatten_keys(en).sort)
  end

  it "has exactly the same server-side keys in en and zh_CN" do
    en = load_locale("server.en.yml")["en"]
    zh = load_locale("server.zh_CN.yml")["zh_CN"]

    expect(flatten_keys(zh).sort).to eq(flatten_keys(en).sort)
  end

  it "provides the admin site-settings category label for the plugin's settings.yml group" do
    en = load_locale("client.en.yml")["en"]
    zh = load_locale("client.zh_CN.yml")["zh_CN"]

    expect(en.dig("admin_js", "admin", "site_settings", "categories", "trade_reputation")).to be_present
    expect(zh.dig("admin_js", "admin", "site_settings", "categories", "trade_reputation")).to be_present
  end
end
