class Response
  def call(input)
    input
      .map do |line|
        _, presses, joltages = line.scan(/^\[(.+)\] ((?:\([0-9,]+\) )+){(.+)}$/).first
        presses = presses.scan(/\(([\d,]+)\)/).flatten.map { |s| s.split(',').map(&:to_i) }
        joltages = joltages.split(',').map(&:to_i)

        states = { joltages.count.times.map { 0 } => 0 }
        puts line

        catch(:counting) do
          loop do
            puts states.size
            states.keys.each do |state|
              presses.each do |toggles|
                count = states[state]
                next if count < 0
                new_state = state.each_with_index.map { |j, i| toggles.include?(i) ? j + 1 : j }
                states[new_state] ||=
                  if new_state.each_with_index.any? { |j, i| j > joltages[i] }
                    -1
                  else
                    count + 1
                  end

                throw(:counting) if new_state == joltages
              end
            end
          end
        end

        puts states[joltages]
        states[joltages]
      end
      .sum
  end
end
