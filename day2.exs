# THOUGHTS and LESSONS LEARNED
#
# on Elixir:
# bit hard to jump into a purely functional approach right after Zig's
# bare-metal more imperative way of doing things.
# There are situations where mutable data-structures may actually feel
# like a more optimal solution.
# I found it pretty hard to reason about performance in a way that
# feels "grounded." Intuitively I feel that I'm probably not being
# super efficient by eg doing multiple passes on the same lists, but
# if I try to mutate the list and avoid passes, the language fights
# against me.
# I'm probably not using the power of the language to its full extent.
# I do like how it enables to build the solution 'from the ground up',
# starting with simple operation, combining them into a larger system, and
# sculpting it into a nice jewel.


ordered_colors = String.graphemes("roygbv")

map = Map.new(Enum.with_index(ordered_colors,
                                  fn element, index ->
                                    {element, index+1}
                                  end))

starting_point = "r"

defmodule Distance do

  # kernel of the algorithm: computes the distance between two points
  # given the specs
  def between_two(current, previous) do
    if current > previous  do
      current - previous
    else
      6 - previous + current
    end
  end

  def between_two(current, previous, map) do
    current = Map.get(map, current)
    previous = Map.get(map, previous)
    between_two(current, previous)
  end

  # recursive function to compute the 'total' distance across a list
  # of points
  def total_sum([head | tail], map, previous, distance_so_far) do
    total_sum(tail,
              map,
              head,
             Distance.between_two(
               head,
               previous,
               map
             ) + distance_so_far
    )
  end

  # base case of the recursive function
  def total_sum([], _map, _previous, distance_so_far) do
    distance_so_far
  end


end

## compute total distance for the string in the input file
{:ok, input} = File.read("day2_input.txt")
waypoints = String.graphemes(String.trim(input))

total = Distance.total_sum(waypoints, map, starting_point, 0)
IO.puts("total: #{inspect(total)}")

# NOTE this is a pretty imperative setup
# need to find a more idiomatic way to go about this

## look into using chunk_every to iterate two indexes at a time?
# eg:
# list
# |> Enum.chunk_every(2, 1, :discard)
# |> Enum.map(fn [current, next] -> next - current end)
#
# Enum.scan might also work


## second star: rearrange path
defmodule SecondStar do
  # base case for the recursive function
  def rearrange([], previous, _map) do
    [previous]
  end

  # recursive function to 'sort' a string: find the char that is the
  # most distant to the previous char and move it to the beginning
  # (right after previous char), then repeat the step with this found char
  def rearrange(list, previous, map) do
    # IO.puts("\nlist: #{inspect(list)}")
    # IO.puts("previous: #{inspect(previous)}")
    max = Enum.max_by(list, fn x -> Distance.between_two(
                             x,
                             previous,
                             map) end )
    # IO.puts("max: #{inspect(max)}")

    # NOTE this of course doesn't strike me as particularly
    # performance-friendly: we iterate twice on the same list.
    # but modifying a list while iterating over it seems quite hard to
    # do in Elixir
    list = List.delete(list, max)
    # IO.puts("list after removal?: #{inspect(list)}")

    # concatenate the previous char, the found max char, and the list
    # (after rearranging it starting from the next char, by recursively
    # calling this function)
    [previous] ++ rearrange(list, max, map)

  end
end

second_result = Enum.drop(
                  # SecondStar.rearrange includes the starting_point at the
                  # beginning of the resulting list, so we drop it
                  SecondStar.rearrange(
                    waypoints, starting_point, map
                  ),
                  1)
IO.puts("\n\n\n")
IO.puts("second_result: #{second_result}")
total = Distance.total_sum(second_result, map, starting_point, 0)
IO.puts("second total: #{inspect(total)}")

################################################################################
## test suite

defmodule Check do
  def test_first(unit_test, map, starting_point) do
    # IO.puts("unit_test: #{inspect(unit_test)}")
    input = Map.get(unit_test, :input)
    # IO.puts("input: #{inspect(input)}")
    expected_total = Map.get(unit_test, :expected_total)
    total = Distance.total_sum(String.graphemes(input), map,
                               starting_point, 0)
    if total == expected_total do
      IO.puts("first success with: #{input}")
    else
      raise "first error testing with: #{input}, expected_total: #{expected_total}, got: #{total}"
    end
  end

  def test_second(unit_test, map, starting_point) do
    # IO.puts("unit_test: #{inspect(unit_test)}")
    input = Map.get(unit_test, :input)
    # IO.puts("input: #{inspect(input)}")
    expected_rearranged = Map.get(unit_test, :expected_rearranged)
    rearranged = Enum.drop(
                  SecondStar.rearrange(
                    String.graphemes(input), starting_point, map
                  ),
                  1)
    if expected_rearranged do
      if rearranged != String.graphemes(expected_rearranged) do
        raise "second error testing with: #{input}, expected_rearranged:
        #{expected_rearranged}, got: #{rearranged}"
      end
    end
    IO.puts("second success with: #{input}, rearranged into: #{Enum.join(rearranged)}")
    # IO.puts("rearranged: #{rearranged}")
    unit_test = Map.put(unit_test, :input,
                        Enum.join(rearranged, "")
                )
    # IO.puts("unit_test before calling: #{inspect(unit_test)}")
    test_first(unit_test, map, starting_point)
  end
end

first_unit_tests = [
  %{input:  "obbvb", expected_total: 16},
  %{input: "roygbv", expected_total: 11},
  %{input: "vbgyor", expected_total: 30},
  %{input: "vvvvvv", expected_total: 35}
]

IO.puts("\n\ntesting the FIRST batch of unit tests: do we compute the \
total correctly?")
Enum.each(
  first_unit_tests,
  fn(ut) -> Check.test_first(ut, map, starting_point) end
)


# second star:
second_unit_tests = [
  %{input:  "vrvbvg", expected_total: 33, expected_rearranged: "rvvvbg"},
  %{input: "groovyyoyo", expected_total: 55},
  %{input: "roygbvroygbvroygbv", expected_total: 103},
]

IO.puts("\n\ntesting the SECOND batch of unit tests: do we rearrange \
and compute the corresponding total correctly?")
Enum.each(
  second_unit_tests,
  fn(ut) -> Check.test_second(ut, map, starting_point) end
)
