my $x = $ENV{CHALK_NO_SUCH} // 1; for my $v ($x) { $v += 4 } for ($x) { $_ x= 2 } print "$x\n";
