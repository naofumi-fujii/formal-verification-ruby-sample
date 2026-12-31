# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lessons/01/discount"
require_relative "../lessons/02/proof"

class Lesson02Test < Minitest::Test
  LOW = Z3.Int("low")
  HIGH = Z3.Int("high")
  PREMISES = [LOW >= 0, LOW <= HIGH].freeze

  def test_buggy_version_is_sat_with_a_real_counterexample
    result = Proof.check(premises: PREMISES, claim: Discount.buggy_model(LOW) <= Discount.buggy_model(HIGH))

    assert_equal :sat, result.answer
    low, high = result.counterexample.values_at("low", "high")
    assert_operator Discount.buggy_pay(low), :>, Discount.buggy_pay(high)
  end

  def test_fixed_version_is_proved
    result = Proof.check(premises: PREMISES, claim: Discount.fixed_model(LOW) <= Discount.fixed_model(HIGH))

    assert_equal :unsat, result.answer
    assert_nil result.counterexample
  end

  def test_contradictory_premises_prove_anything
    contradictory = [*PREMISES, HIGH < 0]
    result = Proof.check(premises: contradictory, claim: Discount.buggy_model(LOW) <= Discount.buggy_model(HIGH))

    assert_equal :unsat, result.answer
    refute Proof.possible?(contradictory)
    assert Proof.possible?(PREMISES)
  end
end
