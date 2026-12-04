my $x = 1; my $z = 5; my $r = \$x; my $g = sub { $r = \$z; join(",", map { $_ // "u" } @_) }; print $g->($$r), "\n";
