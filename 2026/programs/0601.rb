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

    centers = []

    extreme_edges = edges.select { |e| (neighbors[e] & edges).size == 1 }

    targets =
      extreme_edges.map do |id|
        trail = [id]
        loop do
          trail.push(neighbors[trail.last].find { |i| edges.include?(i) && !trail.include?(i) })
          break if trail.count { |i| extreme_edges.include?(i) } == 2
        end
        # subtract corners
        trail[(size - 2) / 2]
      end
      .uniq
      .map do |id|
        seen = [id]
        frontier = [id]
        (size / 2).times do
          frontier = frontier.flat_map { |i| neighbors[i].to_a }.reject { |i| seen.include?(i) }.uniq
          seen += frontier
        end
        frontier
      end

    targets.reduce { |a, b| a & b }
  end
end
