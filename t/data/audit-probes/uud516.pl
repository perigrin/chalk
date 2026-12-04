my $x = [1];  my $s = join ",", map { $_ // "u" } $x->$#*, do { push @$x, 9; "d" }; print "$s\n";
