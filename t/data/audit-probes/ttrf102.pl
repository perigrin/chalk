my $x = "a\n"; my $g = sub { my $v = \$_[0]; chomp $x; $$v // "u" }; print $g->($x), "\n";
