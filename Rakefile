# frozen_string_literal: true

require "minitest/test_task"

Minitest::TestTask.create(:test) do |t|
  t.test_globs = ["test/**/*_test.rb"]
  t.warning = false # z3 gem の中で出る警告を表示しない
end

desc "全レッスンを順に実行する"
task :lessons do
  Dir["lessons/*/run.rb"].sort.each do |lesson|
    ruby lesson, verbose: false
    puts
  end
end

task default: %i[test lessons]
