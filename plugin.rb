# frozen_string_literal: true

# name: discourse-trade-reputation
# about: Trade feedback and reputation for Marketplace transactions
# version: 1.0.0
# authors: Discourse Trade Reputation
# requires: discourse-marketplace >= 1.0.0

enabled_site_setting :trade_reputation_enabled

register_asset "stylesheets/common/trade-reputation.scss"
register_asset "stylesheets/mobile/trade-reputation.scss", :mobile

module ::TradeReputation
  PLUGIN_NAME = "discourse-trade-reputation"
end

require_relative "lib/trade_reputation/engine"
require_relative "lib/trade_reputation/marketplace_bridge"

after_initialize do
  # The marketplace contract is the only source of truth for "this transaction
  # finished". Without it this plugin can do nothing useful, and mounting the
  # routes anyway would show an empty reputation page plus a misleading
  # "temporarily unavailable" error on submit. Guard once, at boot, and leave a
  # log line the operator can act on.
  if TradeReputation::MarketplaceBridge.available?
    Discourse::Application.routes.append do
      get "u/:username/trade" => "users#show", constraints: { username: RouteFormat.username }
      mount ::TradeReputation::Engine, at: "/trade-reputation"
    end
  else
    Rails.logger.error(
      "[trade-reputation] discourse-marketplace >= " \
        "#{TradeReputation::MarketplaceBridge::REQUIRED_VERSION} is required " \
        "(found: #{TradeReputation::MarketplaceBridge.contract_version.inspect}). " \
        "Trade Reputation routes stay disabled until it is installed and enabled.",
    )
  end
end
