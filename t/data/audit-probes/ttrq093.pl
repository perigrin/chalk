sub adder { my $n = shift; sub { $n + shift } } my %ad = map { $_ => adder($_) } 1 .. 3; print join(",", map { $ad{$_}->(10) } sort keys %ad), "\n";
