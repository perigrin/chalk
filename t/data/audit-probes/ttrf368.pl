my $x = 1; sub st { $x = 9 } my $g = sub { my $v = \$_[0]; st(); $$v // "u" }; print $g->($x), "\n";
