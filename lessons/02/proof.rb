# frozen_string_literal: true

require "z3"

# 「成り立たない場合を探して、1 つも無ければ証明」を行う小さな道具。
module Proof
  # answer は :sat（反例がある）か :unsat（反例が無い = 証明できた）。
  # counterexample は反例の値の一覧（変数の名前 => 値）。無ければ nil。
  Result = Data.define(:answer, :counterexample)

  module_function

  # 前提 premises がすべて成り立つとき、主張 claim がいつも成り立つかを調べる。
  def check(premises:, claim:)
    solver = Z3::Solver.new
    premises.each { |premise| solver.assert(premise) }
    solver.assert(~claim) # ここが要点: 主張が「成り立たない」場合を探させる

    if solver.satisfiable? # Z3 が答えを出せなかったときは例外になる
      values = solver.model.to_h { |name, value| [name.to_s, value.to_i] }
      Result.new(answer: :sat, counterexample: values)
    else
      Result.new(answer: :unsat, counterexample: nil)
    end
  end

  # 前提をすべて満たす場合が、そもそも 1 つでもあるかを調べる。
  def possible?(premises)
    solver = Z3::Solver.new
    premises.each { |premise| solver.assert(premise) }
    solver.satisfiable?
  end
end
