my $x = {a=>1};  sub c { $x->{a} = 9; "c" } my @l = (%$x, c()); print join(",", map { $_ // "u" } @l), "\n";
