my $x = $ENV{CHALK_NO_SUCH} // "12"; my $r = \$x; my $y = $x * 2; $$r .= "3"; print "$x $y ", $x + 0, "\n";
