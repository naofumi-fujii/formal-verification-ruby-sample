# frozen_string_literal: true

require_relative "account"
require_relative "model_checker"
require_relative "withdrawal_model"

THREAD_TRIALS = 1_000

# 本物の Thread で 2 人が同時に引き出すテスト。割り込みの起き方は実行するまで分からない。
def thread_test(method_name)
  broken = THREAD_TRIALS.times.count do
    account = Account.new
    2.times.map { Thread.new { account.public_send(method_name) } }.each(&:join)
    account.balance + account.paid != 100
  end
  puts "[1] 本物の Thread で #{THREAD_TRIALS} 回試すテスト: 約束が破れたのは #{broken} 回"
end

# モデル検査器で、割り込みの起き方を全部調べる。
def model_check(people:, lock:)
  result = ModelChecker.new(WithdrawalModel.new(people:, lock:)).run
  if result.status == :ok
    puts "    #{people} 人: 問題なし（全 #{result.states_count} 状態を調べた）"
    return
  end

  puts "    #{people} 人: #{result.status == :broken ? '約束が破れる' : '誰も進めなくなる'}手順を見つけた！"
  result.trace.each.with_index(1) do |(text, state), number|
    puts "      手順#{number}  #{text}"
    puts "             残高 #{state.balance} 円 + 渡した金額 #{state.paid} 円 = #{state.balance + state.paid} 円"
  end
  if result.status == :broken
    puts "      → 100 円しかない口座から、合計 #{result.trace.last.last.paid} 円を渡してしまった"
  else
    puts "      → まだ終わっていない人がいるのに、誰も次へ進めない（デッドロック）"
  end
end

puts "=== レッスン 03: 並行処理のバグをモデル検査で見つける ==="
puts "題材  : 残高 100 円の口座から、何人かが同時に 100 円ずつ引き出す"
puts "約束  : 残高 + 渡した金額 は、いつも 100 円（不変条件）"
puts

puts "■ バグあり版（ロックなし）"
thread_test(:withdraw)
puts "[2] モデル検査: 割り込みの起き方を全部調べる"
model_check(people: 2, lock: false)
puts

puts "■ 直した版（ロックあり）"
thread_test(:withdraw_with_lock)
puts "[2] モデル検査: 割り込みの起き方を全部調べる"
[2, 3, 4].each { |people| model_check(people:, lock: true) }
puts "    調べたのは 2〜4 人の場合だけ。5 人以上でも大丈夫とは、この結果だけでは言えない。"
