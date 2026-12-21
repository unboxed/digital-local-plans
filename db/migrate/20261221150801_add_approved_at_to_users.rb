# frozen_string_literal: true

class AddApprovedAtToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :approved_at, :datetime

    up_only do
      execute "UPDATE users SET approved_at = CURRENT_TIMESTAMP"
    end
  end
end
