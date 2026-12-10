my $s = $ENV{CHALK_NO_SUCH} // 5; my $r = \$s; my $t; my @r = \($t = $s); ${ $r[0] }++; print "$s $t\n";
