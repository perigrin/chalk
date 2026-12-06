my $x = [1, 2]; my $g = sub { my $h = sub { undef $x->[0] }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x->[0]), "\n";
