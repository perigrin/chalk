my $x = 1; my $g = sub { my $v = \$_[0]; { local $_ = 5; $x = $_ }; $$v // "u" }; print $g->($x), "\n";
