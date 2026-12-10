our $Y = $ENV{CHALK_NO_SUCH} // 'ab'; my $x; for my $e ($x = $Y) { $e .= 'z' } print "$x $Y\n";
