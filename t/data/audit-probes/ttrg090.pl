my $r = \my $x; $$r = 5; print $x, $r == \$x ? "same" : "diff", "\n";
