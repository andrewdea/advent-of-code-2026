

ordered_colors = String.graphemes("roygbv")

map = Map.new(Enum.with_index(ordered_colors,
                                  fn element, index ->
                                    {element, index+1}
                                  end))

starting_point = "r"

# input = "obbvb" # expected: 16
# input = "roygbv" # expected: 11
# input = "vbgyor" # expected: 30
# input = "vvvvvv" # expected: 35

{:ok, input} = File.read("day2_input.txt")
waypoints = String.graphemes(String.trim(input))

IO.puts("waypoints: #{inspect(waypoints)}")

# NOTE this is a pretty imperative setup
# need to find a more idiomatic way to go about this
defmodule Distance do
  def single(current, previous) do
    if current > previous  do
      current - previous
    else
      6 - previous + current
    end
  end
end

# test
first_distance = Distance.single(Map.get(map, Enum.at(waypoints, 0)),
                                     Map.get(map, "r"))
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
end

total = Cumulative.total_sum(waypoints, map, starting_point, 0)
IO.puts("total: #{inspect(total)}")
