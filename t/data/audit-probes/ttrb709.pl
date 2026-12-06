my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } my $n = () = (scalar(($x, $y) = (7, 8, 9))); print "$n|$x $y @a\n";
