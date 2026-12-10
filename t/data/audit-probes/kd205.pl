my $s = $ENV{CHALK_NO_SUCH} // 'ab'; my @o; for my $c (split //, $s) { $c .= 'z'; push @o, $c } print "@o $s\n";
