# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lessons/03/account"
require_relative "../lessons/03/model_checker"
require_relative "../lessons/03/withdrawal_model"

class Lesson03Test < Minitest::Test
  def check(...)
    ModelChecker.new(WithdrawalModel.new(...)).run
  end

  def test_without_lock_two_people_can_withdraw_twice
    result = check(people: 2, lock: false)

    assert_equal :broken, result.status
    assert_equal ["A さん: 残高を読む（100 円）",
                  "B さん: 残高を読む（100 円）",
                  "A さん: 100 円を渡し、残高を 0 円に書きかえる",
                  "B さん: 100 円を渡し、残高を 0 円に書きかえる"], result.trace.map(&:first)
    assert_equal 200, result.trace.last.last.paid
  end

  def test_without_lock_one_person_is_safe
    assert_equal :ok, check(people: 1, lock: false).status
  end

  def test_with_lock_every_state_is_safe
    assert_equal :ok, check(people: 2, lock: true).status
    assert_equal :ok, check(people: 3, lock: true).status
  end

  def test_real_account_pays_only_once_when_used_in_order
    account = Account.new
    2.times { account.withdraw_with_lock }

    assert_equal 0, account.balance
    assert_equal 100, account.paid
  end

  # ロックを返し忘れると残りの人が進めなくなる。約束は破れていないが、問題として見つかる。
  def test_forgetting_to_unlock_is_reported_as_stuck
    model = WithdrawalModel.new(people: 2, lock: true)
    model.define_singleton_method(:next_states) do |state|
      super(state).reject { |text, _| text.include?("ロックを返す") }
    end

    assert_equal :stuck, ModelChecker.new(model).run.status
  end
end
