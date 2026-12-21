# frozen_string_literal: true

class GrantAdminToInitialUsers < ActiveRecord::Migration[8.1]
  def change
    up_only do
      execute <<~SQL
        UPDATE users
        SET admin = TRUE
        WHERE email IN ('dan.daly@unboxedconsulting.com')
      SQL
    end
  end
end
