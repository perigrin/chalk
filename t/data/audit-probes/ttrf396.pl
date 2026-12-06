my $x = 1; sub st { $_[0] = 9 } my $g = sub { my $v = \$_[0]; st($x); $$v // "u" }; print $g->($x), "\n";
