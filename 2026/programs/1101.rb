class Response
  def call(input)
    input.reduce(2026) do |acc, line|
      if line =~ /if acc ([<>]) (-?\d+)$/
        _, comparator, value = Regexp.last_match.to_a
        value = value.to_i
        next acc if (comparator == '<') ? acc > value : acc < value
      end

      left, op, right = line.split(' ')[2, 3]

      if op == '+'
        acc + right.to_i
      elsif op == '-'
        left.to_i - acc
      end
    end
  end
end
