my $p = $ENV{CHALK_NO_SUCH} // 6; my $c = 2; print( (($p & $c) == $c) ? "sub\n" : "not\n"); $c = 9; print( (($p & $c) == $c) ? "sub\n" : "not\n");
