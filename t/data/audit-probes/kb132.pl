my $u = $ENV{CHALK_NO_SUCH}; my $z = $ENV{CHALK_NO_SUCH} // 0; my $x = $u || 'd'; my $y = $z && 'q'; print "$x [$y]\n";
