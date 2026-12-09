class Response
  def call(input)
    seed, start, length =
      input
        .each_with_index
        .map do |line, index|
          value = line.split(': ').last
          index.zero? ? value : value.to_i
        end

    n = 1
    string = seed

    loop do
      string += string[n - 1, n].reverse
      break if string.size >= start + length
      n += 1
    end

    # not mvhpqkbfmvhqkbfm
    string[start - 1, length]
  end
end
