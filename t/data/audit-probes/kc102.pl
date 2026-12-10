my $s = $ENV{CHALK_NO_SUCH} // '1.5'; $s++; my $t = ' 3'; $t++; my $u = '3a'; no warnings; $u++; print "$s $t $u\n";
