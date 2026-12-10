my $s = $ENV{CHALK_NO_SUCH} // 'ab'; my $r = \$s; for my $e (my $x = $s) { $e .= 'z'; print "$x " } print "$s\n";
