use strict; my @a; $#a = 3; print scalar(@a), defined $a[0] ? "d" : "u", exists $a[0] ? "e" : "n", "\n";
