return unless RUBY_VERSION >= "3.0.0"

require "test/unit"

require "rbs"
require "rbs/unit_test"

require "prime"

module RBSTypeTest
  class PrimeSingletonTest < Test::Unit::TestCase
    include RBS::UnitTest::TypeAssertions

    library "singleton", "prime"
    testing "singleton(::Prime)"

    def test_each
      assert_send_type(
        "() { (::Integer) -> void } -> void",
        Prime, :each, &proc { break_from_block }
      )

      assert_send_type(
        "(::Integer? ubound) { (::Integer) -> void } -> void",
        Prime, :each, 10, &proc { break_from_block }
      )

      assert_send_type(
        "(::Integer? ubound, ::Prime::PseudoPrimeGenerator generator) { (::Integer) -> void } -> void",
        Prime, :each, 10, Prime::TrialDivisionGenerator.new, &proc { break_from_block }
      )

      assert_send_type(
        "() -> ::Prime::PseudoPrimeGenerator",
        Prime, :each
      )
    end

    def test_int_from_prime_division
      assert_send_type "(::Array[[ ::Integer, ::Integer ]]) -> ::Integer",
                       Prime, :int_from_prime_division, [[3, 1], [19, 1]]
      assert_send_type "(::Array[[ ::Integer, ::Integer ]]) -> ::Rational",
                       Prime, :int_from_prime_division, [[-4, -2]]
    end

    def test_prime?
      assert_send_type "(::Integer) -> bool",
                       Prime, :prime?, 57
    end

    def test_prime_division
      assert_send_type "(::Integer) -> ::Array[[ ::Integer, ::Integer ]]",
                       Prime, :prime_division, 57
    end

    def test_instance
      assert_send_type "() -> ::Prime",
                       Prime, :instance
    end
  end

  class PrimeInstanceTest < Test::Unit::TestCase
    include RBS::UnitTest::TypeAssertions

    library "singleton", "prime"
    testing "::Prime"

    def test_each
      assert_send_type(
        "() { (::Integer) -> void } -> void",
        Prime.instance, :each, &proc { break_from_block }
      )
      assert_send_type(
        "(::Integer? ubound) { (::Integer) -> void } -> void",
        Prime.instance, :each, 10, &proc { break_from_block }
      )
      assert_send_type(
        "(::Integer? ubound, ::Prime::PseudoPrimeGenerator generator) { (::Integer) -> void } -> void",
        Prime.instance, :each, 10, Prime::TrialDivisionGenerator.new, &proc { break_from_block }
      )
      assert_send_type(
        "() -> ::Prime::PseudoPrimeGenerator",
        Prime.instance, :each
      )
    end

    def test_int_from_prime_division
      assert_send_type "(::Array[[ ::Integer, ::Integer ]]) -> ::Integer",
                       Prime.instance, :int_from_prime_division, [[3, 1], [19, 1]]
      assert_send_type "(::Array[[ ::Integer, ::Integer ]]) -> ::Rational",
                       Prime.instance, :int_from_prime_division, [[-4, -2]]
    end

    def test_prime?
      assert_send_type "(::Integer value) -> bool",
                       Prime.instance, :prime?, 57
    end

    def test_prime_division
      assert_send_type "(::Integer) -> ::Array[[ ::Integer, ::Integer ]]",
                       Prime.instance, :prime_division, 57
    end
  end

  class PrimeEratosthenesGeneratorSingletonTest < Test::Unit::TestCase
    include RBS::UnitTest::TypeAssertions

    library "singleton", "prime"
    testing "singleton(::Prime::EratosthenesGenerator)"

    def test_new
      assert_send_type "() -> ::Prime::EratosthenesGenerator",
                       Prime::EratosthenesGenerator, :new
      refute_send_type "(::Integer) -> ::Prime::EratosthenesGenerator",
                       Prime::EratosthenesGenerator, :new, 10
    end
  end

  class PrimeTrialDivisionGeneratorSingletonTest < Test::Unit::TestCase
    include RBS::UnitTest::TypeAssertions

    library "singleton", "prime"
    testing "singleton(::Prime::TrialDivisionGenerator)"

    def test_new
      assert_send_type "() -> ::Prime::TrialDivisionGenerator",
                       Prime::TrialDivisionGenerator, :new
      refute_send_type "(::Integer) -> ::Prime::TrialDivisionGenerator",
                       Prime::TrialDivisionGenerator, :new, 10
    end
  end

  class PrimeGenerator23SingletonTest < Test::Unit::TestCase
    include RBS::UnitTest::TypeAssertions

    library "singleton", "prime"
    testing "singleton(::Prime::Generator23)"

    def test_new
      assert_send_type "() -> ::Prime::Generator23",
                       Prime::Generator23, :new
      refute_send_type "(::Integer) -> ::Prime::Generator23",
                       Prime::Generator23, :new, 10
    end
  end

  class PrimePseudoPrimeGeneratorTest < Test::Unit::TestCase
    include RBS::UnitTest::TypeAssertions

    library "singleton", "prime"
    testing "::Prime::PseudoPrimeGenerator"

    def generator
      Prime::EratosthenesGenerator.new.tap { |g| g.upper_bound = 10 }
    end

    def test_with_index
      assert_send_type "() { (::Integer, ::Integer) -> void } -> void",
                       generator, :with_index do |prime, index| end
      assert_send_type "(::Integer) { (::Integer, ::Integer) -> void } -> void",
                       generator, :with_index, 1 do |prime, index| end
    end

    def test_with_object
      assert_send_type "(::Array[::Integer]) { (::Integer, ::Array[::Integer]) -> void } -> void",
                       generator, :with_object, [] do |prime, array| array << prime end
    end
  end
end
