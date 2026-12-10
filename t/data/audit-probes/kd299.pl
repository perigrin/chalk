my $s = $ENV{CHALK_NO_SUCH} // 'ab'; my $x; for my $e ($x = $s) { $e .= 'z' } print "$x $s\n";
