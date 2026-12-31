# frozen_string_literal: true

require_relative "../01/discount"
require_relative "proof"

LOW = Z3.Int("low") # 安い買い物の合計
HIGH = Z3.Int("high") # 高い買い物の合計

# 約束: low の支払額 <= high の支払額
def promise(model)
  model.call(LOW) <= model.call(HIGH)
end

def report(result)
  case result
  in { answer: :sat, counterexample: }
    puts "  答え: sat（充足可能）= 約束が破れる場合がある"
    puts "  反例: low = #{counterexample['low']} 円、high = #{counterexample['high']} 円"
  in { answer: :unsat }
    puts "  答え: unsat（充足不能）= 約束が破れる場合は 1 つも無い → 証明できた"
  end
end

puts "=== レッスン 02: 反例が無いことを示して証明する ==="
puts "前提  : 0 <= low <= high（low は安い買い物の合計、high は高い買い物の合計）"
puts "約束  : low の支払額 <= high の支払額"
puts "聞き方: 前提を満たすのに、約束が「成り立たない」整数の組はあるか？"
puts

premises = [LOW >= 0, LOW <= HIGH]

puts "■ バグあり版"
report(Proof.check(premises:, claim: promise(Discount.method(:buggy_model))))
puts

puts "■ 直した版"
report(Proof.check(premises:, claim: promise(Discount.method(:fixed_model))))
puts "  0 以上の整数の組は無限にあるので、テストで全部を試すことはできない。"
puts "  Z3 は値を 1 つずつ試すのでなく、式の性質から「無い」と結論している。"
puts

puts "■ 落とし穴: 前提が矛盾していると、バグあり版まで「証明」できてしまう"
contradictory = [LOW >= 0, LOW <= HIGH, HIGH < 0]
puts "  前提: 0 <= low <= high、しかも high < 0（ありえない）"
report(Proof.check(premises: contradictory, claim: promise(Discount.method(:buggy_model))))
puts "  前提を満たす組が 1 つも無いので、約束が破れる組も無い。中身の無い証明になっている。"
puts "  前提を満たす組はあるか？ 正しい前提: #{Proof.possible?(premises) ? 'ある' : '無い'}" \
     " / 矛盾した前提: #{Proof.possible?(contradictory) ? 'ある' : '無い'}"
