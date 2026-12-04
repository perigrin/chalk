use v5.36; sub outer($x) { my sub inner($y) { $x + $y } inner(1) + inner(2) } sub rec($n) { my sub go($k, $acc) { $k ? __SUB__->($k - 1, $acc * $k) : $acc } go($n, 1) } say outer(10), " ", rec(5);
