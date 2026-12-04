my $x = {a=>[1]};  sub c { $x->{a}[0] = 9; "c" } my @l = ($x->{a}[0], c()); print join(",", map { $_ // "u" } @l), "\n";
