class Response
  DIRECTIONS = [
    [0, -1], # north
    [1, 0], # east
    [0, 1], # south
    [-1, 0] # west
  ].freeze

  def call(input)
    regions = [[]]

    input.each do |line|
      if line == ''
        regions.push([])
        next
      end

      regions.last.push(line.split(''))
    end

    regions.map do |region|
      robots_of(region).map do |x, y|
        seek_shelter(region, x, y)
      end.sum
    end.reduce { |a, b| a * b }
  end

  private

  def robots_of(region)
    result = []

    region.each_with_index do |row, y|
      row.each_with_index do |cell, x|
        result.push([x, y]) if cell == '@'
      end
    end

    result
  end

  def seek_shelter(region, x, y)
    distance = 0
    seen = [[x, y]]
    frontier = [[x, y]]
    exits = exits_of(region)

    loop do
      frontier = frontier.map { |x, y| exits[[x, y]].reject { |c| seen.include?(c) } }.flatten(1).uniq
      seen += frontier
      distance += 1
      break if frontier.any? { |x, y| region[y][x] == 'S' }
    end

    distance
  end

  def exits_of(region)
    result = {}

    region.each_with_index do |row, y|
      row.each_with_index do |cell, x|
        next unless %w(@ S .).include?(cell)
        cell_exits = []

        DIRECTIONS.each do |dx, dy|
          x2 = x + dx
          y2 = y + dy
          if x2 >= 0 && y2 >= 0 && region[y2] && %w(@ S .).include?(region[y2][x2])
            cell_exits.push([x2, y2])
          end
        end

        result[[x, y]] = cell_exits
      end
    end

    result
  end
end
