my $x = 1; my $w = sub { undef $_[0] }; $w->($x); print defined $x ? "d" : "u", "\n";
