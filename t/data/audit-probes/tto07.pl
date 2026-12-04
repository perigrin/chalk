my $x = 1; my $g = sub { undef $x; my ($a) = @_; $a // "u" }; print $g->($x), "\n";
