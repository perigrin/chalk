sub c1 { my @r; for (@_) { push @r, $_ if $_ } @r ? @r : () } my @a = (c1(0), c1(1, 2)); print scalar(@a), "\n";
