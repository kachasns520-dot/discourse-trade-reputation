# frozen_string_literal: true

module TradeReputation
  # Keeps stored feedback honest when the marketplace side changes underneath
  # it. A transaction can stop being `completed` because an operator repaired
  # data, a restore rolled the database back, or the marketplace tables were
  # rebuilt. The feedback row is kept for audit but marked `orphaned`, and every
  # public aggregate ignores it.
  #
  # Runs before a profile is rendered, so totals are correct on the next view
  # without a background job. Cost is three queries (pluck ids, contract batch
  # lookup, update_all) per profile, independent of how many feedback rows the
  # user has.
  class Feedbacks::Reconcile
    def self.for_reviewee!(user_id)
      return if !TradeReputation::MarketplaceBridge.available?

      transaction_ids =
        TradeReputation::Feedback.active.where(orphaned_at: nil, reviewee_id: user_id).distinct.pluck(
          :marketplace_transaction_id,
        )
      return if transaction_ids.empty?

      states = ::Marketplace::TradeContract.transaction_states(transaction_ids)
      # Only an explicitly cancelled transaction invalidates feedback. A
      # missing id or a pending one is left alone: a missing row is what a
      # different database or a partial restore looks like, and a pending row
      # with feedback is impossible through the app (feedback needs a completed
      # transaction), so treating either as invalid would wipe real history.
      invalid = transaction_ids.select { |id| states[id] == :cancelled }
      return if invalid.empty?

      now = Time.zone.now
      TradeReputation::Feedback.where(
        marketplace_transaction_id: invalid,
        orphaned_at: nil,
      ).update_all(orphaned_at: now, updated_at: now)
    end
  end
end
