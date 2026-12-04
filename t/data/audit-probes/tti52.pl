my @a = ([1, 2], [3, 4]); my @b = ([5, 6], [7, 8]); my @c; for my $i (0..1) { for my $j (0..1) { $c[$i][$j] += $a[$i][$_] * $b[$_][$j] for 0..1 } } print join(";", map { join(",", @$_) } @c), "\n";
