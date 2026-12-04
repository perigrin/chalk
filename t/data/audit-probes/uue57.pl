my @a; $a[5] = 1; print scalar(@a), defined $a[2] ? "d" : "u", exists $a[2] ? "e" : "n", exists $a[5] ? "e" : "n", "\n"; $#a = 1; print scalar(@a), "\n"; $#a = -1; print scalar(@a), "\n";
