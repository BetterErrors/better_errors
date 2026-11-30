module BetterErrors
  class ExceptionHint
    def initialize(exception)
      @exception = exception
    end

    def hint
      case exception
      when NoMethodError
        /\Aundefined method [`'](?<method>[^']+)' for (?<receiver>.+)/.match(exception.message) do |match|
          receiver = match[:receiver]
          if receiver == "nil" || receiver.start_with?("nil:")
            return "Something is `nil` when it probably shouldn't be."
          elsif (klass = receiver_class_name(receiver)) && !klass.start_with?('0x')
            return "`#{match[:method]}` is being called on a `#{klass}` object, "\
              "which might not be the type of object you were expecting."
          end
        end
      when NameError
        /\Aundefined local variable or method [`'](?<method>[^']+)' for/.match(exception.message) do |match|
          return "`#{match[:method]}` is probably misspelled."
        end
      end
    end

    private

    attr_reader :exception

    # Ruby 3.3 changed the receiver part of NoMethodError messages from
    # "1:Integer" to "an instance of Integer", "class String" and "module Kernel".
    def receiver_class_name(receiver)
      case receiver
      when /\Aan instance of (?<klass>[\w:]+)\z/ then $~[:klass]
      when /\Aclass [\w:]+\z/ then "Class"
      when /\Amodule [\w:]+\z/ then "Module"
      when /\A[^:]+:(?<klass>\w+)/ then $~[:klass]
      end
    end
  end
end
