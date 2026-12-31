# frozen_string_literal: true

require "z3"

# 題材: 「合計が 1000 円以上なら 10% 引き」の支払額の計算。
#
# 同じ計算を 2 通りに書いてある。
#   buggy_pay / fixed_pay     … 普段書く Ruby のコード（実物）
#   buggy_model / fixed_model … 同じ計算を Z3 の式で書いたもの（モデル）
# Z3 が調べるのはモデルのほう。2 つがずれていないことは test/lesson01_test.rb で確かめている。
module Discount
  module_function

  # バグあり版: 1000 円以上なら、合計の全体を 10% 引きにする。
  def buggy_pay(total)
    total >= 1000 ? total * 9 / 10 : total
  end

  # 直した版: 1000 円を超えた分だけを 10% 引きにする。
  def fixed_pay(total)
    total >= 1000 ? 1000 + (total - 1000) * 9 / 10 : total
  end

  # buggy_pay のモデル。Z3 の式では if の代わりに「条件.ite(真のとき, 偽のとき)」と書く。
  def buggy_model(total)
    (total >= 1000).ite(total * 9 / 10, total)
  end

  # fixed_pay のモデル。
  def fixed_model(total)
    (total >= 1000).ite((total - 1000) * 9 / 10 + 1000, total)
  end

  # 守りたい約束: 高い買い物の支払額が、安い買い物の支払額より少なくならない。
  # 約束を破る [low, high]（安い合計, 高い合計）を Z3 に探させる。1 つも無ければ nil を返す。
  def find_counterexample(model)
    low = Z3.Int("low") # まだ値が決まっていない整数。どの整数にもなりうる
    high = Z3.Int("high")

    solver = Z3::Solver.new
    solver.assert(low >= 0)
    solver.assert(low <= high)
    solver.assert(model.call(low) > model.call(high)) # 約束が破れている
    return nil unless solver.satisfiable?

    [solver.model[low].to_i, solver.model[high].to_i]
  end
end
