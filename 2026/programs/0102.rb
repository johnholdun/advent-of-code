class Response
  def call(input)
    input
      .uniq
      .sort_by { |i| input.count(i) }
      .first(3)
      .inject (1) { |a, b| a.to_i * b.to_i }
  end
end
