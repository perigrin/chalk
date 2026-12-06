my $x = 1; sub st { undef $x } my $g = sub { my $v = \$_[0]; st(); $$v // "u" }; print $g->($x), "\n";
