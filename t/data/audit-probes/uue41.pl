my $i = 0; my @a = (0, 0, 0); $a[$i++] = $i; $a[$i] = ++$i; print join(",", map { $_ // "u" } @a), "\n";
