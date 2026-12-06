my @a = map { { n => $_ } } 3, 1, 2; my @s = sort { $a->{n} <=> $b->{n} } @a; print join(",", map { $_->{n} } @s), "\n";
