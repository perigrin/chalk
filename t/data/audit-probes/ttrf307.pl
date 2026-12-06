my $x = 1; my $rx = \$x; my $g = sub { my $h = sub { undef $x }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($$rx), "\n";
