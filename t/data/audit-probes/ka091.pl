my @a = (1, 2, 3); delete $a[1]; print exists $a[1] ? "e" : "n", defined $a[1] ? "d" : "u", scalar(@a), "\n";
