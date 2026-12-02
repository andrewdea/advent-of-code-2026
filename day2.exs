

ordered_colors = String.graphemes("roygbv")

map = Map.new(Enum.with_index(ordered_colors,
                                  fn element, index ->
                                    {element, index+1}
                                  end))

starting_point = "r"

{:ok, input} = File.read("day2_input.txt")
waypoints = String.graphemes(String.trim(input))

# IO.puts("waypoints: #{inspect(waypoints)}")

defmodule Distance do
  def single(current, previous) do
    if current > previous  do
      current - previous
    else
      6 - previous + current
    end
  end

  def single(current, previous, map) do
    current = Map.get(map, current)
    previous = Map.get(map, previous)
    if current > previous  do
      current - previous
    else
      6 - previous + current
    end
  end
end

# test
first_distance = Distance.single(Map.get(map, Enum.at(waypoints, 0)),
                                     Map.get(map, starting_point))
IO.puts("first_distance: #{first_distance}")

defmodule Cumulative do
  def total_sum([head | tail], map, previous, distance_so_far) do
    total_sum(tail,
              map,
              head,
             Distance.single(
               Map.get(map, head),
               Map.get(map, previous)
             ) + distance_so_far
    )
  end

  def total_sum([], _map, _previous, distance_so_far) do
    distance_so_far
  end

  
  def distances_over_list(list, map, starting_point) do
    Enum.map(list, fn x -> Distance.single(
                             Map.get(map, x),
                             starting_point) end)
  end


end

total = Cumulative.total_sum(waypoints, map, starting_point, 0)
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
# distances =
#   Cumulative.distances_over_list(test_input_g,
#                                  map,
#                                  Map.get(map, starting_point))
# IO.puts("test_input: #{test_input}")
# IO.puts("distances: #{inspect(distances)}")

# max = Enum.max_by(test_input_g, fn x -> Distance.single(
#                              x,
#                              starting_point,
#                              map) end )
# IO.puts("max_from_map: #{inspect(max)}")



# sorted = Enum.sort_by(test_input_g, fn x -> Distance.single(
#                              Map.get(map, x),
#                              Map.get(map, starting_point)) end )
# IO.puts("sorted: #{inspect(sorted)}")

# to sort all:
# a function that takes in:
# a letter (previous)
# a list
# operation:
# get the max_by
# remove it from the array
# concat (previous + max_by + this_function(max_by, remaining_array))
# if array is of len 1, return this item
IO.puts("\n\n\n")
defmodule SecondStar do
  def rearrange([], previous, _map) do
    [previous]
  end

  def rearrange(list, previous, map) do
    # IO.puts("\nlist: #{inspect(list)}")
    # IO.puts("previous: #{inspect(previous)}")
    max = Enum.max_by(list, fn x -> Distance.single(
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

    [previous] ++ rearrange(list, max, map)
    
  end
end

# IO.puts("test_input_g: #{inspect(test_input_g)}")

second_result = Enum.drop(
                  SecondStar.rearrange(
                    waypoints, starting_point, map
                  ),
                  1)
IO.puts("second_result: #{second_result}")
total = Cumulative.total_sum(second_result, map, starting_point, 0)
IO.puts("second total: #{inspect(total)}")


## test suite
input = "obbvb" # expected: 16,
expected = 16
total = Cumulative.total_sum(String.graphemes(input), map, starting_point, 0)
if total == expected do # testing faulty input
  IO.puts("success with: #{input}")
else
  raise "error testing with: #{input}, expected: #{expected}, got: #{total}"
end

input = "roygbv"
expected = 11
total = Cumulative.total_sum(String.graphemes(input), map, starting_point, 0)
if total == expected do # testing faulty input
  IO.puts("success with: #{input}")
else
  raise "error testing with: #{input}, expected: #{expected}, got: #{total}"
end

input = "vbgyor"
expected = 30
total = Cumulative.total_sum(String.graphemes(input), map, starting_point, 0)
if total == expected do # testing faulty input
  IO.puts("success with: #{input}")
else
  raise "error testing with: #{input}, expected: #{expected}, got: #{total}"
end

input = "vvvvvv"
expected = 35
total = Cumulative.total_sum(String.graphemes(input), map, starting_point, 0)
if total == expected do # testing faulty input
  IO.puts("success with: #{input}")
else
  raise "error testing with: #{input}, expected: #{expected}, got: #{total}"
end

# second star:

input = "vrvbvg"
expected_total = 33
expected_rearranged = String.graphemes("rvvvbg")
rearranged = Enum.drop(
                  SecondStar.rearrange(
                    String.graphemes(input), starting_point, map
                  ),
                  1)
if rearranged == expected_rearranged do # testing faulty input
  IO.puts("success with: #{input}")
else
  raise "error testing with: #{input}, expected: #{expected_rearranged}, got: #{rearranged}"
end
total = Cumulative.total_sum(rearranged, map, starting_point, 0)
if total == expected_total do # testing faulty input
  IO.puts("success with: #{input}")
else
  raise "error testing with: #{input}, expected: #{expected_total}, got: #{total}"
end

input = "groovyyoyo"
expected_total = 55
rearranged = Enum.drop(
                  SecondStar.rearrange(
                    String.graphemes(input), starting_point, map
                  ),
                  1)
total = Cumulative.total_sum(rearranged, map, starting_point, 0)
if total == expected_total do # testing faulty input
  IO.puts("success with: #{input}")
else
  raise "error testing with: #{input}, expected: #{expected_total}, got: #{total}"
end

input = "roygbvroygbvroygbv"
expected_total = 103
rearranged = Enum.drop(
                  SecondStar.rearrange(
                    String.graphemes(input), starting_point, map
                  ),
                  1)
total = Cumulative.total_sum(rearranged, map, starting_point, 0)
if total == expected_total do # testing faulty input
  IO.puts("success with: #{input}")
else
  raise "error testing with: #{input}, expected: #{expected_total}, got: #{total}"
end
# test_input_g = String.graphemes(test_input)


