my $x = 1; sub w { undef $_[0] } w($x); print defined $x ? "d" : "u", "\n";
