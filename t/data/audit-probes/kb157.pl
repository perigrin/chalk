my $y = $ENV{CHALK_NO_SUCH} // 'a'; my $r = \$y; my $x; ($x = $y) .= 'z'; print "$x $y\n";
