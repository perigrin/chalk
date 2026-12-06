my $x = [1, 2]; my $g = sub { undef $x->[0]; join ",", map { $_ // "u" } @_ }; print $g->($x->[0]), "\n";
