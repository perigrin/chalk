my $x = {a=>[1]};  my @l = ($x->{a}[0], $x->{a}[0] = 9); print join(",", map { $_ // "u" } @l), "\n";
