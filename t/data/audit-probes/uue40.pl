my $i = 0; my @a = (10, 20, 30); my $v = $a[$i++] + $a[$i++]; print "$v$i\n"; $a[$i] = $i++; print join(",", map { $_ // "u" } @a), "\n";
