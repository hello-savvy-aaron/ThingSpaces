module ShortCodeGenerator
  extend ActiveSupport::Concern

  # Base36 alphabet (0-9, a-z) - lowercase only to match validation
  BASE36_ALPHABET = "0123456789abcdefghijklmnopqrstuvwxyz".freeze
  BASE62_ALPHABET = BASE36_ALPHABET # Alias for backward compatibility

  class_methods do
    # Generate a unique short code
    def generate_short_code(length: 6)
      loop do
        code = random_short_code(length)
        return code unless exists?(short_code: code)
      end
    end

    private

    # Generate a random base36 string (lowercase alphanumeric)
    def random_short_code(length)
      length.times.map { BASE36_ALPHABET[SecureRandom.random_number(36)] }.join
    end
  end

  # Convert integer to base36 string (for sequential IDs)
  def self.encode_id(id, min_length: 6)
    return BASE36_ALPHABET[0] * min_length if id.zero?

    result = []
    while id > 0
      result << BASE36_ALPHABET[id % 36]
      id /= 36
    end

    code = result.reverse.join
    code = code.rjust(min_length, BASE36_ALPHABET[0]) if code.length < min_length
    code
  end

  # Convert base36 string back to integer
  def self.decode(code)
    code.chars.reduce(0) do |acc, char|
      acc * 36 + BASE36_ALPHABET.index(char)
    end
  end
end
