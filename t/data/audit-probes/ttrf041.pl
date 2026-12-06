my $x = 1; my $g = sub { my $h = sub { $x = undef }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
