my $s = $ENV{CHALK_NO_SUCH} // 'ab'; for (my $x = $s) { s/a/A/; print "$x " } print "$s\n";
