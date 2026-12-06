my $x = 1; my $g = sub { my $v = \$_[0]; sub { $x = 9 }->(); $$v // "u" }; print $g->($x), "\n";
