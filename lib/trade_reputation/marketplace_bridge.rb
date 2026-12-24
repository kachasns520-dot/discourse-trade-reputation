# frozen_string_literal: true

module TradeReputation
  # Single place that answers "is the marketplace contract we depend on
  # present and new enough?". Before this existed the same check was copied in
  # the controller and the service, which drifts easily and gives users a
  # misleading "temporarily unavailable" message when the real problem is a
  # missing plugin.
  module MarketplaceBridge
    REQUIRED_VERSION = 1

    module_function

    def available?
      return false unless defined?(::Marketplace::TradeContract)

      contract = ::Marketplace::TradeContract

      contract.respond_to?(:completed_transaction_info) &&
        contract.respond_to?(:transaction_states) &&
        contract.const_defined?(:VERSION, false) &&
        contract::VERSION == REQUIRED_VERSION
    end

    def contract_version
      return nil unless defined?(::Marketplace::TradeContract)
      return nil unless ::Marketplace::TradeContract.const_defined?(:VERSION, false)

      ::Marketplace::TradeContract::VERSION
    end
  end
end
