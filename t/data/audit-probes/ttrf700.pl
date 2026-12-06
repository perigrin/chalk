my $x = [1, 2]; my $g = sub { my $v = \$_[0]; undef $x->[0]; $$v // "u" }; print $g->($x->[0]), "\n";
