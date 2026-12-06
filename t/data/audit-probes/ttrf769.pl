my $x = {k => 1}; my $g = sub { my $v = \$_[0]; undef $x->{k}; $$v // "u" }; print $g->($x->{k}), "\n";
