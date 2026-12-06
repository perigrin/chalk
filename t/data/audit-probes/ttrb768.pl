my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } my $n = () = (($x += 1) *= 2); print "$n|$x $y @a\n";
