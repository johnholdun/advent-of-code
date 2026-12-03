class Response
  def call(input)
    grid = input.map { |l| l.split('').map { |c| c == '#' } }
    count = 0

    (0..grid.size - 1).each do |y1|
      (0..grid.first.size - 2).each do |x1|
        next unless grid[y1][x1]

        ((x1 + 1)..grid.first.size - 1).each do |x2|
          y2 = y1 + (x2 - x1)
          if grid[y1][x2] && y2 < grid.size && grid[y2][x1] && grid[y2][x2]
            count += 1
          end
        end
      end
    end

    count
  end
end
