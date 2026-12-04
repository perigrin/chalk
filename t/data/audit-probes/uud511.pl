my $x = [1];  my @l = ($x->$#*, push @$x, 9); print join(",", map { $_ // "u" } @l), "\n";
