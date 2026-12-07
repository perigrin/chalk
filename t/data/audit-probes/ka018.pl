use v5.40; my $p = $ENV{CHALK_NO_SUCH} // 6; my $r = ($p & 2) == 2 ? true : false; print $r ? "T" : "F", "[", (($p & 1) ? true : false), "]\n";
