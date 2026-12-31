# frozen_string_literal: true

# 残高 100 円の口座から、何人かが同時に 100 円ずつ引き出す様子のモデル。
# lessons/03/account.rb の動きを「1 歩ずつ」に分けて書いてある。
class WithdrawalModel
  # 1 人分の状態。step は次にすること、memo は自分が読んだ残高。
  Person = Data.define(:step, :memo)
  # 全体の状態。lock_owner はロックを持っている人（いなければ nil）。
  State = Data.define(:balance, :paid, :lock_owner, :people)

  # 次の一歩。割り込みは、この一歩と一歩の間でだけ起きるとみなす。
  WITHOUT_LOCK = { read: :write, write: :done }.freeze
  WITH_LOCK = { lock: :read, read: :write, write: :unlock, unlock: :done }.freeze

  def initialize(people:, lock:)
    @names = ("A".."Z").first(people)
    @following = lock ? WITH_LOCK : WITHOUT_LOCK
  end

  def initial
    first_step = @following.keys.first
    people = @names.to_h { |name| [name, Person.new(step: first_step, memo: nil)] }
    State.new(balance: 100, paid: 0, lock_owner: nil, people:)
  end

  # 誰が次に動くかは決まっていないので、動ける人それぞれの場合を全部返す。
  def next_states(state)
    @names.filter_map { |name| advance(state, name) }
  end

  # 不変条件: 残高と渡した金額を足すと、いつも最初の 100 円になる。
  def invariant?(state)
    state.balance + state.paid == 100
  end

  def finished?(state)
    state.people.values.all? { |person| person.step == :done }
  end

  private

  # name さんを 1 歩だけ進める。進めないときは nil を返す。
  def advance(state, name)
    memo = state.people[name].memo

    case state.people[name].step
    when :lock
      move(state, name, "ロックを取る", lock_owner: name) if state.lock_owner.nil?
    when :read
      move(state, name, "残高を読む（#{state.balance} 円）", memo: state.balance)
    when :write
      if memo >= 100
        move(state, name, "100 円を渡し、残高を #{memo - 100} 円に書きかえる",
             balance: memo - 100, paid: state.paid + 100)
      else
        move(state, name, "残高が足りないので断る")
      end
    when :unlock
      move(state, name, "ロックを返す", lock_owner: nil)
    end
  end

  # [説明, 次の状態] を作る。
  def move(state, name, text, memo: state.people[name].memo, **changes)
    person = Person.new(step: @following.fetch(state.people[name].step), memo:)
    ["#{name} さん: #{text}", state.with(people: state.people.merge(name => person), **changes)]
  end
end
