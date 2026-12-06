use strict; my @a = (1, 2, 3); delete $a[1]; print scalar(@a), exists $a[1] ? "e" : "n", defined $a[1] ? "d" : "u", "\n";
