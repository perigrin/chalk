our $Y = $ENV{CHALK_NO_SUCH} // 'ab'; for my $e (my $x = $Y) { $e .= 'z'; print "$x " } print "$Y\n";
