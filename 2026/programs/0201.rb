class Response
  ORDER = %w(r o y g b v).freeze

  def call(input)
    input
      .first
      .split('')
      .inject(0) do |position, destination|
        distance = ORDER.index(destination) - position % ORDER.size
        distance += ORDER.size if distance <= 0
        position + distance
      end
  end
end
