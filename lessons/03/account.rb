# frozen_string_literal: true

# 残高 100 円の口座（実物の Ruby のコード）。
# lessons/03/withdrawal_model.rb は、このコードの動きを写したモデル。
class Account
  attr_reader :balance, :paid

  def initialize
    @balance = 100
    @paid = 0 # これまでに渡した金額の合計
    @mutex = Mutex.new
  end

  # バグあり版: 残高を読んでから書くまでの間に、ほかの人が割り込める。
  def withdraw
    current = @balance
    return if current < 100

    @paid += 100
    @balance = current - 100
  end

  # 直した版: ロックを持っている 1 人だけが、読んでから書き終えるまでを行える。
  def withdraw_with_lock
    @mutex.synchronize { withdraw }
  end
end
