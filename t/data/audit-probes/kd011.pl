our $Y = $ENV{CHALK_NO_SUCH} // 'ab'; for (my $x = $Y) { s/a/A/; print "$_ " } print "$Y\n";
