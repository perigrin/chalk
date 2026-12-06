my $x = 1; my $rx = \$x; my $g = sub { undef $x; join ",", map { $_ // "u" } @_ }; print $g->($$rx), "\n";
