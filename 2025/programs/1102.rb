class Response
  def call(input)
    outputs =
      input
        .map do |line|
          name, outs = line.split(': ')
          [name, outs.split(' ')]
        end.to_h

    paths = [['svr']]
    count = 0

    loop do
      puts paths.size
      new_paths = []

      paths.each do |path|
        outputs[path.last].each do |next_device|
          if next_device == 'out'
            if path.include?('fft') && path.include?('dac')
              count += 1
            end
          else
            new_paths.push(path + [next_device])
          end
        end
      end

      break if paths == new_paths
      paths = new_paths
    end

    count
  end
end
