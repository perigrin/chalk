my $d = $ENV{CHALK_NO_SUCH} // 0; my $x = 10; eval { $x %= $d }; my $y = -7 % 3; my $z = 7 % -3; print "$x $y $z\n";
