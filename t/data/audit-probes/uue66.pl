my @a = (1..3); my @b = map { my $x = $_; $x * 2 } @a; my $s = 0; $s += $_ for @b; my $c = grep { $_ > 2 } @b; my ($f) = grep { $_ > 2 } @b; print "$s$c$f\n";
