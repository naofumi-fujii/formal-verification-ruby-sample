# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lessons/01/discount"

class Lesson01Test < Minitest::Test
  def test_buggy_version_has_a_counterexample_that_also_breaks_the_real_code
    low, high = Discount.find_counterexample(Discount.method(:buggy_model))

    assert_operator low, :<=, high
    assert_operator Discount.buggy_pay(low), :>, Discount.buggy_pay(high)
  end

  def test_fixed_version_has_no_counterexample
    assert_nil Discount.find_counterexample(Discount.method(:fixed_model))
  end

  def test_fixed_version_pays_the_expected_amounts
    assert_equal 999, Discount.fixed_pay(999)
    assert_equal 1000, Discount.fixed_pay(1000)
    assert_equal 1900, Discount.fixed_pay(2000)
  end

  # モデルが実物とずれていると証明の意味がなくなるので、同じ答えになるかを確かめる。
  def test_models_match_the_real_code
    (0..3000).each do |total|
      assert_equal Discount.buggy_pay(total), Discount.buggy_model(Z3.Const(total)).simplify.to_i
      assert_equal Discount.fixed_pay(total), Discount.fixed_model(Z3.Const(total)).simplify.to_i
    end
  end
end
