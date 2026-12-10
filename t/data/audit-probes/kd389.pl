my $x; my $r = ($x = $ENV{CHALK_NO_SUCH} // 'cd') =~ tr/c/C/r; print "$r $x\n";
