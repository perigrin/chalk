my $r = \undef; my $v = eval { $$r = 1; 1 }; print $v ? "v" : "died", "\n";
