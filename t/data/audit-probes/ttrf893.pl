my $x = 1; my $g = sub { my $v = \$_[0]; undef $x if @_ > 0; $$v // "u" }; print $g->($x), "\n";
