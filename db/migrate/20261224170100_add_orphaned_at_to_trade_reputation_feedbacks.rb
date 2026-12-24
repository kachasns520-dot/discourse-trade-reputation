# frozen_string_literal: true

# Feedback whose transaction is no longer completed is kept for audit but must
# not contribute to public reputation. `orphaned_at` is deliberately a separate
# column instead of another `moderation_status` value: the existing status shape
# check stays untouched, and the two ideas stay orthogonal (a row can be
# staff-invalidated OR orphaned, never both).
class AddOrphanedAtToTradeReputationFeedbacks < ActiveRecord::Migration[8.0]
  INDEX_NAME = "idx_trade_reputation_feedbacks_orphaned"

  def change
    add_column :trade_reputation_feedbacks, :orphaned_at, :datetime
    add_index :trade_reputation_feedbacks,
              :orphaned_at,
              where: "orphaned_at IS NOT NULL",
              name: INDEX_NAME
  end
end
