my $x = 1; my $rx = \$x; my $g = sub { undef $x; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($$rx), "\n";
