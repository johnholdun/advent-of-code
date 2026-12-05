require 'set'

class Response
  def call(input)
    buttons = input.first.split(' ').map { |b| b[1...-1] }
    results = Set.new([0])

    loop do
      new_results = Set.new
      results.each do |number|
        buttons.each do |b|
          new_result = press(number, b)
          new_results.add(new_result) if new_result.to_s.size <= 4 && !results.include?(new_result)
        end
      end

      break if new_results.empty?
      results += new_results
    end

    results.to_a.sum
  end

  private

  def press(current, operation)
    case operation
    when /^\d+$/
      (current.to_s + operation).to_i
    when /^\*\d+$/
      current * operation[1..].to_i
    when /^\/\d+$/
      current / operation[1..].to_f.floor.to_i
    when /^\d+->\d+$/
      from, to = operation.split('->')
      current.to_s.gsub(from, to).to_i
    when 'oct'
      current.to_s(8).to_i
    when 'bksp'
      current.to_s[0...-1].to_i
    else
      raise "uhhh #{operation}"
    end
  end
end
