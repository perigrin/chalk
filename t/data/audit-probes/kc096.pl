my $s = $ENV{CHALK_NO_SUCH} // 'aa'; no warnings; $s--; my $t = ''; $t++; my $u; $u++; print "$s $t $u\n";
