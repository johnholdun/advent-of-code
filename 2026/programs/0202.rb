class Response
  ORDER = %w(r o y g b v).freeze
  POSITIONS = ORDER.each_with_index.to_a.map(&:last).freeze

  def call(input)
    operations =
      input
        .first
        .split('')
        .each_with_object(POSITIONS.map { |v| [v, 0] }.to_h) do |v, counts|
          counts[ORDER.index(v)] += 1
        end

    position = 0

    while true
      destination =
        POSITIONS
          .reverse
          .rotate(ORDER.size - position % ORDER.size - 1)
          .find { |p| operations[p] > 0 }

      break unless destination

      operations[destination] -= 1
      distance = destination - position % ORDER.size
      distance += ORDER.size if distance <= 0
      position += distance
    end

    position
  end
end
