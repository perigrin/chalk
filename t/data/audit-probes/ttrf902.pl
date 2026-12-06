my $x = 1; my $g = sub { my $h = sub { undef $x if @_ > 0 }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
