my $x = 1; my $rx = \$x; my $g = sub { my $v = \$_[0]; undef $x; $$v // "u" }; print $g->($$rx), "\n";
