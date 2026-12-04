my $x = 1; my $w = sub { $_[0] = undef }; $w->($x); print defined $x ? "d" : "u", "\n";
