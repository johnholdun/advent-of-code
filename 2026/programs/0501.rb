require 'set'

class Response
  def call(input)
    buttons = input.first.split(' ').map { |b| b[1...-1] }
    results = Set.new

    buttons.each do |a|
      buttons.each do |b|
        buttons.each do |c|
          results.add([a, b, c].inject(0) { |s, x| press(s, x) })
        end
      end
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
