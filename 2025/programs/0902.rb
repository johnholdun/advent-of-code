class Response
  def call(input)
    pairs = input.map { |l| l.split(',').map(&:to_i) }

    xs = pairs.map(&:first).sort
    ys = pairs.map(&:last).sort

    x_min = xs.first
    x_max = xs.last
    y_min = ys.first
    y_max = ys.last

    additions = []
    subtractions = []
    chunks = []

    (pairs + pairs[0, 2]).each_cons(3) do |a, b, c|
      directions =
        [[a, b], [b, c]].map do |(x1, y1), (x2, y2)|
          if x1 == x2
            y1 < y2 ? :down : :up
          elsif y1 == y2
            x1 < x2 ? :right : :left
          else
            raise "uhhh #{[a, b, c, d].inspect}"
          end
        end

      clockwise = [%i(up right), %i(right down), %i(down left), %i(left up)].include?(directions)
      points = [a, b, c]
      x1, _, x2 = points.map(&:first).sort
      y1, _, y2 = points.map(&:last).sort
      chunks.push([x1, y1, x2, y2, clockwise])
    end

    # puts chunks.map(&:inspect)
    # exit

    pairs.each_with_index do |(x1, y1), index|
      x2, y2 = pairs[(index + 1) % pairs.size]

      next if x1 == x2

      raise "uhhh" unless y1 == y2

      if x2 > x1
        subtractions.push([x1, x2, y1])
      else
        additions.push([x2, x1, y1])
      end
    end

    # puts additions.map { |x1, x2, y| "+ #{x1} #{x2} #{y} " }
    # puts subtractions.map { |x1, x2, y| "- #{x1} #{x2} #{y} " }

    biggest = 0
    insides = []

    pairs.each_with_index do |(x1, y1), i|
      (i + 1...pairs.size).each do |i2|
        x2, y2 = pairs[i2]
        l, r = [x1, x2].sort
        t, b = [y1, y2].sort

        area_chunks = chunks.select { |cx1, cy1, cx2, cy2, _| cx1 <= l + 1 && cx2 >= r - 1 && cy1 <= t + 1 && cy2 >= b - 1 }
        inside = area_chunks.size > 0 && area_chunks.all?(&:last)
        next unless inside
        insides.push([x1, y1, x2, y2])

        # valid = additions.any? { |left, right, bottom| l > left && r < right && b < bottom }
        # valid = valid && subtractions.none? { |left, right, bottom| l > left && r < right && b < bottom }
        # next unless valid

        area = ((x2 - x1).abs + 1) * ((y2 - y1).abs + 1)
        biggest = [area, biggest].max
      end
    end

    puts insides.inspect
    exit

    map = ''

    (0..y_max + 1).each do |y|
      (0..x_max + 2).each do |x|
        if pairs.include?([x, y])
          map += pairs.index([x, y]).to_s
        else
          # point_chunks = chunks.select { |x1, y1, x2, y2, _| (x1..x2).include?(x) && (y1..y2).include?(y) }
          # inside = point_chunks.size > 0 && point_chunks.all?(&:last)
          # this_additions = additions.select { |l, r, b| x > l && x < r && y < b }
          # this_subtractions = subtractions.select { |l, r, b| x > l && x < r && y < b + 1 }
          # value = this_additions.count - this_subtractions.count
          # value = 10 + value if value < 0
          # if value != 0
          #   puts "[#{x}, #{y}]: #{this_additions.inspect} / #{this_subtractions.inspect}"
          # end
          inside = insides.any? { |x1, y1, x2, y2| x >= x1 && x <= x2 && y >= y1 && y <= y2 }
          map += inside ? 'O' : '.'
        end
      end
      map += "\n"
    end

    puts map

    biggest
  end
end
