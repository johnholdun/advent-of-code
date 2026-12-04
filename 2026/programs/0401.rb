class Response
  def call(input)
    input.map do |line|
      chars = line.split('')
      len = 1

      loop do
        instruction = chars[0...len]

        break if chars.each_slice(len).all? do |slice|
          slice.each_with_index.all? do |c, i|
            if c == '?' || instruction[i] == c
              true
            elsif instruction[i] == '?'
              instruction[i] = c
              true
            else
              false
            end
          end
        end

        len += 1
        break if len == chars.size
      end

      len
    end.sum
  end
end
