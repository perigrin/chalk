our $Y = $ENV{CHALK_NO_SUCH} // "ab\n"; chomp(my $t = $Y); chop(my $u = $Y); print length($Y), length($t), length($u), "\n";
