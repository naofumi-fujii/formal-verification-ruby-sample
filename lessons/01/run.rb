# frozen_string_literal: true

require_relative "discount"

RANDOM_TRIALS = 10_000
MAX_TOTAL = 1_000_000

# [合計, 期待する支払額] の例を使う、普通のテスト。
def example_test(pay, examples)
  passed = examples.count { |total, expected| pay.call(total) == expected }
  puts "[1] 例を使ったテスト: #{examples.size} 件中 #{passed} 件が通過"
  puts "    #{examples.map { |total, expected| "#{total}円→#{expected}円" }.join('  ')}"
end

# でたらめな合計の組をたくさん作り、約束が破れていないかを見るテスト。
def random_test(pay)
  random = Random.new(42) # 毎回同じ結果になるよう、乱数の種を固定する
  broken = RANDOM_TRIALS.times.count do
    low, high = [random.rand(0..MAX_TOTAL), random.rand(0..MAX_TOTAL)].sort
    pay.call(low) > pay.call(high)
  end
  puts "[2] ランダムテスト: #{RANDOM_TRIALS} 組を調べて、約束が破れたのは #{broken} 組"
end

# Z3 に反例を探させ、見つかった値を本物の Ruby の関数にも入れて確かめる。
def z3_search(pay, model)
  low, high = Discount.find_counterexample(model)
  if low.nil?
    puts "[3] Z3: 反例は 1 つも無い（なぜこれで証明になるかはレッスン 02 で）"
    return
  end

  puts "[3] Z3: 反例を見つけた！ 本物の Ruby のコードに入れてみると…"
  puts "    合計 #{low} 円の人の支払い → #{pay.call(low)} 円"
  puts "    合計 #{high} 円の人の支払い → #{pay.call(high)} 円"
  if pay.call(low) > pay.call(high)
    puts "    → 高い買い物なのに支払いが少ない。本物のコードのバグだと確かめられた"
  else
    puts "    → 本物のコードでは約束が破れていない。モデルが実物とずれている"
  end
end

puts "=== レッスン 01: テストでは見つからないバグを Z3 が見つける ==="
puts "題材  : 合計が 1000 円以上なら 10% 引き"
puts "約束  : 高い買い物の支払額が、安い買い物の支払額より少なくならない"
puts

puts "■ バグあり版（合計の全体を 10% 引き）"
buggy = Discount.method(:buggy_pay)
example_test(buggy, [[0, 0], [500, 500], [999, 999], [1000, 900], [2000, 1800]])
random_test(buggy)
z3_search(buggy, Discount.method(:buggy_model))
puts

puts "■ 直した版（1000 円を超えた分だけ 10% 引き）"
fixed = Discount.method(:fixed_pay)
example_test(fixed, [[0, 0], [500, 500], [999, 999], [1000, 1000], [2000, 1900]])
random_test(fixed)
z3_search(fixed, Discount.method(:fixed_model))
