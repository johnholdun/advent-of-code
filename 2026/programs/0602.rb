require 'set'

class Response
  def call(input)
    ids = Set.new
    neighbors = Hash.new { |h, k| h[k] = Set.new }

    input.each do |line|
      destinations = line.split(/[-,]/).map(&:to_i)
      source = destinations.shift
      ids.add(source)
      destinations.each do |destination|
        ids.add(destination)
        neighbors[source].add(destination)
        neighbors[destination].add(source)
      end
    end

    corners = ids.select { |i| neighbors[i].size == 2 }
    edges = ids.select { |i| neighbors[i].size == 3 }

    trail = [corners.first]

    loop do
      edge = neighbors[trail.last].find { |id| !trail.include?(id) && (edges.include?(id) || corners.include?(id)) }
      trail.push(edge)
      break if corners.include?(edge)
    end

    size = edges.size / 4 + 2

    grid = [trail]
    seen = trail

    (size - 1).times do
      row =
        grid.last.map do |cell|
          neighbors[cell].find { |i| !seen.include?(i) }
        end
      seen += row
      grid.push(row)
    end

    targets = [
      [1, 47, 30],
      [2, 29, 59],
      [3, 56, 35]
    ]

    iteration = 0

    loop do
      break if targets.all? { |id, x, y| grid[y - 1][x - 1] == id }

      positions = [1, 2, 3, 2026]

      grid.each_with_index do |row, y|
        row.each_with_index do |cell, x|
          index = positions.index(cell)
          positions[index] = [x + 1, y + 1] if index
        end
      end

      if positions.each_with_index.all? do |(x, y), i|
        i == 0 ||
        i > 2 ||
        (x - positions[i - 1][0] == targets[i][1] - targets[i - 1][1]) &&
        (y - positions[i - 1][1] == targets[i][2] - targets[i - 1][2])
      end
        dx = targets[0][1] - positions[0][0]
        dy = targets[0][2] - positions[0][1]

        return "#{positions[3][0] + dx},#{positions[3][1] + dy}"
      end

      if iteration == 4
        # flip
        grid = grid.map(&:reverse)
      else
        # rotate 90deg cw
        # new x is width - y - 1
        # new y is x
        grid2 = []
        grid.each_with_index do |row, y|
          row.each_with_index do |cell, x|
            x2 = size - y - 1
            y2 = x
            grid2[y2] ||= []
            grid2[y2][x2] = cell
          end
        end
        grid = grid2
      end

      iteration += 1
    end
  end
end
