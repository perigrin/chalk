my $x = 1; my $c = sub { \$x }; print $c->() == \$x ? "same" : "diff", "\n";
