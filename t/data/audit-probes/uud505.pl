my $x = [1];  my @l = ($x->@*, $x->[0] = 9); print join(",", map { $_ // "u" } @l), "\n";
