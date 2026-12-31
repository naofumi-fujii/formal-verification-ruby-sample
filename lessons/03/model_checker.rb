# frozen_string_literal: true

# 全部の状態を順に調べる、小さなモデル検査器。
#
# 調べるモデルには、次の 4 つのメソッドが必要。
#   initial            … 最初の状態
#   next_states(state) … 次に起こりうることを [説明, 次の状態] の一覧で返す
#   invariant?(state)  … どの状態でも成り立つべき条件（不変条件）を満たすか
#   finished?(state)   … 全員の処理が終わった状態か
class ModelChecker
  # status は :ok（問題なし）、:broken（不変条件が破れた）、:stuck（途中で誰も進めなくなった）。
  # trace は問題の状態までの手順（[説明, 状態] の一覧）。問題が無ければ空。
  Result = Data.define(:status, :trace, :states_count)

  def initialize(model)
    @model = model
  end

  # 最初の状態から 1 歩で行ける状態、2 歩で行ける状態…の順に調べる（幅優先探索）。
  # 近い順に調べるので、見つかる手順はいちばん短いものになる。
  def run
    start = @model.initial
    @came_from = { start => nil } # 見つけた状態 => [説明, 1 つ前の状態]
    queue = [start]

    until queue.empty?
      state = queue.shift
      return result(:broken, state) unless @model.invariant?(state)

      nexts = @model.next_states(state)
      return result(:stuck, state) if nexts.empty? && !@model.finished?(state)

      nexts.each do |text, next_state|
        next if @came_from.key?(next_state) # 前に見つけた状態は、もう調べなくてよい

        @came_from[next_state] = [text, state]
        queue << next_state
      end
    end

    Result.new(status: :ok, trace: [], states_count: @came_from.size)
  end

  private

  def result(status, state)
    Result.new(status:, trace: trace_to(state), states_count: @came_from.size)
  end

  # 問題の状態から 1 つ前へ順に戻り、最初からの手順を組み立てる。
  def trace_to(state)
    trace = []
    while (text, previous = @came_from[state])
      trace.unshift([text, state])
      state = previous
    end
    trace
  end
end
