class Response
  def call(input)
    @lines =
      input.map do |line|
        case line
        when /^(.+) is at ([-+]?\d+),([-+]?\d+)$/
          _, id, x, y = Regexp.last_match.to_a
          [id, :absolute, x.to_i, y.to_i]
        when /^(.+) is ([-+]?\d+),([-+]?\d+) from (.+)$/
          _, id, x, y, ref = Regexp.last_match.to_a
          [id, :relative, x.to_i, y.to_i, ref]
        when /^(.+) is between (.+) and (.+)$/
          _, id, b1, b2 = Regexp.last_match.to_a
          [id, :between, b1, b2]
        else
          raise "ummm… #{line}"
        end
      end

    resolve('SHOVEL').join(',')
  end

  private

  def resolve(id)
    @lines.each_with_index do |line, index|
      if line.first == id
        case line[1]
        when :absolute
          return line[2, 2]
        when :relative
          x, y = resolve(line[4])
          x += line[2]
          y += line[3]
          @lines[index] = [line.first, :absolute, x, y]
          return [x, y]
        when :between
          refs = line[2, 2].map { |id2| resolve(id2) }
          xs = refs.map(&:first).sort
          ys = refs.map(&:last).sort
          x = xs[0] + (xs[1] - xs[0]) / 2
          y = ys[0] + (ys[1] - ys[0]) / 2
          @lines[index] = [line.first, :absolute, x, y]
          return [x, y]
        end
      end
    end
  end
end
