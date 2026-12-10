my $s = $ENV{CHALK_NO_SUCH} // 'ab'; for my $e (my $x = $s) { $e .= 'z'; print "$x " } print "$s\n";
