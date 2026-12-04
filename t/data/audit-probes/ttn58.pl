my $x = 1; my $g = sub { undef $x; @_ }; my @l = $g->($x); print defined $l[0] ? "d" : "u", "\n";
