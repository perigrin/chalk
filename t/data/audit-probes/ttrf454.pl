our $x = 1; my $g = sub { $main::x = 9; my $v = shift; $v // "u" }; print $g->($x), "\n";
