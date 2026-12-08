my $t = 0; my @subs = map { my $k = $_; sub { $t += $k } } 1 .. 3; $_->() for @subs; print "$t\n";
