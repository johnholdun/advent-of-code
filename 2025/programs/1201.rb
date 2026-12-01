class Response
  def call(input)
    shapes = []
    regions = []

    input.each do |line|
      if line == ''
        next
      end

      if line =~ /^(\d+)x(\d+):((?: \d+)+)$/
        _, width, height, quantities = Regexp.last_match.to_a
        regions.push([width.to_i, height.to_i, quantities.strip.split(' ').map(&:to_i)])
      elsif line =~ /^\d+:$/
        shapes.push([])
      else
        if line !~ /^[#.]+$/
          raise "ummm…#{line.inspect}"
        end

        shapes.last.push(line.split('').map { |c| c == '#' })
      end
    end

    shapes.each_with_index do |shape, index|
      shapes[index] = [
        with_flipped(shape),
        with_flipped(rotate(shape)),
        with_flipped(rotate(rotate(shape))),
        with_flipped(rotate(rotate(rotate(shape))))
      ].flatten(1).uniq
    end

    # shape_placements = []
    # shapes.each_with_index do |shape_variations, shape_index|
    #   shape_placements[[shape_index, 0, ]]
    #   max_quantity = regions.map { |r| r[2][shape_index] }
    #   shape_variations.each do |shape_variation|
    #     max_quantity.times do |quantity|
    #       shape_placements[[shape_index, quantity]] = shape_placements[[shape_index, quantity - 1]] || []
    #     end
    #   end
    # end

    regions.each_with_index.count do |(width, height, quantities), region_index|
      # next unless region_index.zero?
      # we need to find a placement that fits exactly one of each member of region_shapes
      region_shapes = quantities.each_with_index.map { |q, i| [shapes[i]] * q }.flatten(1)
      placements = [{}]

      region_shapes.each_with_index do |shape_variations, shape_index|
        puts "#{region_index} #{shape_index + 1}/#{region_shapes.size} #{placements.size}…"
        next_placements = []

        placements.each do |placement|
          shape_variations.each do |shape_variation|
            # does this variation fit into this placement anywhere? if so, add all those options for the next shape to test
            (0..height - shape_variation.size).each do |y|
              (0..width - shape_variation.first.size).each do |x|
                next_placement = placement.dup
                fits = true

                shape_variation.each_with_index do |row, sy|
                  next unless fits

                  row.each_with_index do |filled, sx|
                    next unless fits
                    next unless filled

                    key = (y + sy) * width + x + sx
                    if next_placement[key]
                      fits = false
                    else
                      next_placement[key] = true
                    end
                  end
                end

                next_placements.push(next_placement) if fits
              end
            end
          end
        end

        placements = next_placements
      end

      placements.size > 0
    end
  end

  private

  def with_flipped(shape)
    [shape, shape.reverse, shape.map(&:reverse)]
  end

  def rotate(shape)
    # input:
    #
    # 012
    # 345
    # 678
    #
    # output:
    #
    # 258
    # 147
    # 036

    rows = shape.size
    cols = shape.first.size

    new_shape = cols.times.map { [] }

    shape.each_with_index do |row, y|
      row.each_with_index do |cell, x|
        new_shape[rows - x - 1][y] = cell
      end
    end

    new_shape
  end
end
