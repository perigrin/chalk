my $x = 1; my $g = sub { my $v = \$_[0]; $x ||= 9; $x &&= 8; $$v // "u" }; print $g->($x), "\n";
