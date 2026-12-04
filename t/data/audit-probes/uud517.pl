my $x = {a=>1};  my @l = ($x->{a}, $x->{a} = 9); print join(",", map { $_ // "u" } @l), "\n";
