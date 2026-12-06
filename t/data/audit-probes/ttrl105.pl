sub w { wantarray ? "l" : "s" } my @a = map { w() } 1; my @b = grep { w() eq "s" } 1; my @c = sort { w() cmp w() } 1, 2; print "@a", scalar(@b), "\n";
