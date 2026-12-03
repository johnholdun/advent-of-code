class Response
  def call(input)
    @grid = input.map { |l| l.split('').map { |c| c == '#' } }
    count = 0

    (0..cols - 2).each do |x1|
      (0..rows - 2).each do |y1|
        next unless on?(x1, y1)

        (1...cols).each do |length|
          dx = length
          dy = 0

          loop do
            if (
              on?(x1 + dx, y1 + dy) &&
              on?(x1 + dx - dy, y1 + dy + dx) &&
              on?(x1 - dy, y1 + dx)
            )
              count += 1
            end

            dx -= 1
            dy += 1
            break if dx == 0
          end
        end
      end
    end

    count
  end

  private

  attr_reader :grid

  def rows
    @rows ||= grid.size
  end

  def cols
    @cols ||= grid.first.size
  end

  def on?(x, y)
    x >= 0 && y >= 0 && grid[y] && grid[y][x]
  end
end
