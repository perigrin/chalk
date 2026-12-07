my $x = 5; my $r = \$x; $$r++; ${$r} .= "a"; print "$x ", ref($r), "\n";
