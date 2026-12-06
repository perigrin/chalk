my %x = (k => 1); my $g = sub { my $v = \$_[0]; $x{j} = 5; $$v // "u" }; print $g->($x{k}), "\n";
