our $g = 1; my $r = \$g; { local $g = 2; print $$r } print $$r, "\n";
